// Generated from DiffLangParser.g4 by ANTLR 4.13.2
@preconcurrency import Antlr4

/**
 * This class provides an empty implementation of {@link DiffLangParserVisitor},
 * which can be extended to create a visitor which only needs to handle a subset
 * of the available methods.
 *
 * @param <T> The return type of the visit operation. Use {@link Void} for
 * operations with no return type.
 */
internal class DiffLangParserBaseVisitor<T>: AbstractParseTreeVisitor<T> {
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitGeometryProgram(_ ctx: DiffLangParser.GeometryProgramContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitGeometrySeparator(_ ctx: DiffLangParser.GeometrySeparatorContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitGeometryStatement(_ ctx: DiffLangParser.GeometryStatementContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitOpenSubset(_ ctx: DiffLangParser.OpenSubsetContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitChartTransition(_ ctx: DiffLangParser.ChartTransitionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitGeometryMap(_ ctx: DiffLangParser.GeometryMapContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitGeometryParameterList(_ ctx: DiffLangParser.GeometryParameterListContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitGeometryParameters(_ ctx: DiffLangParser.GeometryParametersContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitGeometryParameter(_ ctx: DiffLangParser.GeometryParameterContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCleanExpression(_ ctx: DiffLangParser.CleanExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCleanOr(_ ctx: DiffLangParser.CleanOrContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCleanAnd(_ ctx: DiffLangParser.CleanAndContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCleanComparison(_ ctx: DiffLangParser.CleanComparisonContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCleanAdditive(_ ctx: DiffLangParser.CleanAdditiveContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCleanMultiplicative(_ ctx: DiffLangParser.CleanMultiplicativeContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCleanUnary(_ ctx: DiffLangParser.CleanUnaryContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCleanPower(_ ctx: DiffLangParser.CleanPowerContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCleanPostfix(_ ctx: DiffLangParser.CleanPostfixContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCleanSuffix(_ ctx: DiffLangParser.CleanSuffixContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCleanArguments(_ ctx: DiffLangParser.CleanArgumentsContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCleanArgument(_ ctx: DiffLangParser.CleanArgumentContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCleanPrimary(_ ctx: DiffLangParser.CleanPrimaryContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCleanElements(_ ctx: DiffLangParser.CleanElementsContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCleanName(_ ctx: DiffLangParser.CleanNameContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitGeometricDocument(_ ctx: DiffLangParser.GeometricDocumentContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitGeometricLine(_ ctx: DiffLangParser.GeometricLineContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitGeometricDeclaration(_ ctx: DiffLangParser.GeometricDeclarationContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitChartDeclaration(_ ctx: DiffLangParser.ChartDeclarationContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitChartCoordinate(_ ctx: DiffLangParser.ChartCoordinateContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCoordinateBound(_ ctx: DiffLangParser.CoordinateBoundContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitDimension(_ ctx: DiffLangParser.DimensionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitExpressionUnit(_ ctx: DiffLangParser.ExpressionUnitContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCompilationUnit(_ ctx: DiffLangParser.CompilationUnitContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitModuleDefinition(_ ctx: DiffLangParser.ModuleDefinitionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitProgramDefinition(_ ctx: DiffLangParser.ProgramDefinitionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitSubroutineDefinition(_ ctx: DiffLangParser.SubroutineDefinitionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitFunctionDefinition(_ ctx: DiffLangParser.FunctionDefinitionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitParameters(_ ctx: DiffLangParser.ParametersContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitParameter(_ ctx: DiffLangParser.ParameterContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitModuleBody(_ ctx: DiffLangParser.ModuleBodyContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitModuleEnd(_ ctx: DiffLangParser.ModuleEndContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitStatement(_ ctx: DiffLangParser.StatementContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitBindingDeclaration(_ ctx: DiffLangParser.BindingDeclarationContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitAssignmentStatement(_ ctx: DiffLangParser.AssignmentStatementContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitLvalue(_ ctx: DiffLangParser.LvalueContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitAssignmentOperator(_ ctx: DiffLangParser.AssignmentOperatorContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitPrintStatement(_ ctx: DiffLangParser.PrintStatementContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitPrintItem(_ ctx: DiffLangParser.PrintItemContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitPrintSeparator(_ ctx: DiffLangParser.PrintSeparatorContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitIfStatement(_ ctx: DiffLangParser.IfStatementContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitInlineOrBlockStatement(_ ctx: DiffLangParser.InlineOrBlockStatementContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitForStatement(_ ctx: DiffLangParser.ForStatementContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitWhileStatement(_ ctx: DiffLangParser.WhileStatementContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitGotoStatement(_ ctx: DiffLangParser.GotoStatementContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitGosubStatement(_ ctx: DiffLangParser.GosubStatementContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitReturnStatement(_ ctx: DiffLangParser.ReturnStatementContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCallStatement(_ ctx: DiffLangParser.CallStatementContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitModuleCall(_ ctx: DiffLangParser.ModuleCallContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitArgumentList(_ ctx: DiffLangParser.ArgumentListContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitArgument(_ ctx: DiffLangParser.ArgumentContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitInputStatement(_ ctx: DiffLangParser.InputStatementContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitReadStatement(_ ctx: DiffLangParser.ReadStatementContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitDataStatement(_ ctx: DiffLangParser.DataStatementContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitIoTarget(_ ctx: DiffLangParser.IoTargetContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitTargetLabel(_ ctx: DiffLangParser.TargetLabelContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitArrayIndices(_ ctx: DiffLangParser.ArrayIndicesContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitValueArray(_ ctx: DiffLangParser.ValueArrayContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitValueArrayExpression(_ ctx: DiffLangParser.ValueArrayExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitExpression(_ ctx: DiffLangParser.ExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitLogicalOrExpression(_ ctx: DiffLangParser.LogicalOrExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitLogicalXorExpression(_ ctx: DiffLangParser.LogicalXorExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitLogicalAndExpression(_ ctx: DiffLangParser.LogicalAndExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitBitwiseOrExpression(_ ctx: DiffLangParser.BitwiseOrExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitBitwiseXorExpression(_ ctx: DiffLangParser.BitwiseXorExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitBitwiseAndExpression(_ ctx: DiffLangParser.BitwiseAndExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitEqualityExpression(_ ctx: DiffLangParser.EqualityExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitRelationalExpression(_ ctx: DiffLangParser.RelationalExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitShiftExpression(_ ctx: DiffLangParser.ShiftExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitAdditiveExpression(_ ctx: DiffLangParser.AdditiveExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitMultiplicativeExpression(_ ctx: DiffLangParser.MultiplicativeExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitPowerExpression(_ ctx: DiffLangParser.PowerExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitUnaryExpression(_ ctx: DiffLangParser.UnaryExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitPrimaryExpression(_ ctx: DiffLangParser.PrimaryExpressionContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitCallableName(_ ctx: DiffLangParser.CallableNameContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitLiteral(_ ctx: DiffLangParser.LiteralContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitVariableReference(_ ctx: DiffLangParser.VariableReferenceContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitIdentifier(_ ctx: DiffLangParser.IdentifierContext) -> T? { return visitChildren(ctx) }
    /**
     * {@inheritDoc}
     *
     * <p>The default implementation returns the result of calling
     * {@link #visitChildren} on {@code ctx}.</p>
     */
    internal func visitStatementSeparator(_ ctx: DiffLangParser.StatementSeparatorContext) -> T? { return visitChildren(ctx) }
}