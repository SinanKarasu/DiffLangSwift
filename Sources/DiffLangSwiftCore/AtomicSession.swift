import Foundation

/// An immutable view of a live DiffLang session.
///
/// Backends perform expensive work against this value outside actor isolation.
/// Results are committed only if the originating revision is still current.
public struct DiffLangSessionSnapshot: Hashable, Codable, Sendable {
    public var revision: UInt64
    public var program: DiffLangProgramIR
    public var bindings: [String: DiffLangValue]
    public var lastResult: DiffLangExecutionResult?

    public init(
        revision: UInt64,
        program: DiffLangProgramIR,
        bindings: [String: DiffLangValue],
        lastResult: DiffLangExecutionResult?
    ) {
        self.revision = revision
        self.program = program
        self.bindings = bindings
        self.lastResult = lastResult
    }
}

public enum DiffLangAtomicSessionError: Error, Hashable, Sendable {
    case staleRevision(expected: UInt64, actual: UInt64)
    case revisionOverflow
}

extension DiffLangAtomicSessionError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .staleRevision(let expected, let actual):
            return "DiffLang session revision \(expected) is stale; the current revision is \(actual)."
        case .revisionOverflow:
            return "The DiffLang session revision counter overflowed."
        }
    }
}

/// The narrow concurrency boundary for a live DiffLang document or REPL.
///
/// Reads, program replacement, binding transactions, and result publication
/// are serialized by the actor. Tensor operations and other expensive work are
/// deliberately absent: callers take a snapshot, compute concurrently, and
/// use compare-and-swap publication to prevent stale results from winning.
public actor DiffLangAtomicSession {
    private var revision: UInt64 = 0
    private var program: DiffLangProgramIR
    private var bindings: [String: DiffLangValue]
    private var lastResult: DiffLangExecutionResult?

    public init(
        program: DiffLangProgramIR,
        bindings: [String: DiffLangValue] = [:]
    ) {
        self.program = program
        self.bindings = bindings
    }

    public func snapshot() -> DiffLangSessionSnapshot {
        DiffLangSessionSnapshot(
            revision: revision,
            program: program,
            bindings: bindings,
            lastResult: lastResult
        )
    }

    @discardableResult
    public func replaceProgram(
        _ replacement: DiffLangProgramIR,
        ifRevision expectedRevision: UInt64? = nil
    ) throws -> DiffLangSessionSnapshot {
        try require(expectedRevision)
        try advanceRevision()
        program = replacement
        lastResult = nil
        return snapshot()
    }

    @discardableResult
    public func transactBindings(
        ifRevision expectedRevision: UInt64? = nil,
        _ transaction: @Sendable (inout [String: DiffLangValue]) throws -> Void
    ) throws -> DiffLangSessionSnapshot {
        try require(expectedRevision)
        var replacement = bindings
        try transaction(&replacement)
        try advanceRevision()
        bindings = replacement
        lastResult = nil
        return snapshot()
    }

    /// Publishes a completed computation only if no intervening edit or
    /// binding transaction changed the session.
    @discardableResult
    public func publish(
        _ result: DiffLangExecutionResult,
        basedOn sourceRevision: UInt64
    ) -> Bool {
        guard sourceRevision == revision else { return false }
        lastResult = result
        return true
    }

    private func require(_ expectedRevision: UInt64?) throws {
        guard let expectedRevision else { return }
        guard expectedRevision == revision else {
            throw DiffLangAtomicSessionError.staleRevision(
                expected: expectedRevision,
                actual: revision
            )
        }
    }

    private func advanceRevision() throws {
        let (next, overflow) = revision.addingReportingOverflow(1)
        guard !overflow else { throw DiffLangAtomicSessionError.revisionOverflow }
        revision = next
    }
}

public struct DiffLangSnapshotComputation: Hashable, Codable, Sendable {
    public var sourceRevision: UInt64
    public var result: DiffLangExecutionResult

    public init(sourceRevision: UInt64, result: DiffLangExecutionResult) {
        self.sourceRevision = sourceRevision
        self.result = result
    }
}

/// Runs reference evaluation away from any session actor.
public struct DiffLangSnapshotExecutor: Sendable {
    public init() {}

    public func run(
        _ snapshot: DiffLangSessionSnapshot,
        entryPoint: String? = nil,
        priority: TaskPriority? = nil
    ) async -> DiffLangSnapshotComputation {
        await Task.detached(priority: priority) {
            var interpreter = DiffLangReferenceInterpreter(
                program: snapshot.program,
                bindings: snapshot.bindings
            )
            return DiffLangSnapshotComputation(
                sourceRevision: snapshot.revision,
                result: interpreter.run(entryPoint: entryPoint)
            )
        }.value
    }
}
