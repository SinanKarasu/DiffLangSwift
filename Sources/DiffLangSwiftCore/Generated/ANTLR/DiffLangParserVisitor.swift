// Generated from DiffLangParser.g4 by ANTLR 4.13.2
@preconcurrency import Antlr4

/**
 * This interface defines a complete generic visitor for a parse tree produced
 * by {@link DiffLangParser}.
 *
 * @param <T> The return type of the visit operation. Use {@link Void} for
 * operations with no return type.
 */
internal class DiffLangParserVisitor<T>: ParseTreeVisitor<T> {
    /**
     * Visit a parse tree produced by {@link DiffLangParser#geometryProgram}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitGeometryProgram(_ ctx: DiffLangParser.GeometryProgramContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#geometrySeparator}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitGeometrySeparator(_ ctx: DiffLangParser.GeometrySeparatorContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#geometryStatement}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitGeometryStatement(_ ctx: DiffLangParser.GeometryStatementContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#openSubset}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitOpenSubset(_ ctx: DiffLangParser.OpenSubsetContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#chartTransition}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitChartTransition(_ ctx: DiffLangParser.ChartTransitionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#geometryMap}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitGeometryMap(_ ctx: DiffLangParser.GeometryMapContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#geometryParameterList}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitGeometryParameterList(_ ctx: DiffLangParser.GeometryParameterListContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#geometryParameters}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitGeometryParameters(_ ctx: DiffLangParser.GeometryParametersContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#geometryParameter}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitGeometryParameter(_ ctx: DiffLangParser.GeometryParameterContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#cleanExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCleanExpression(_ ctx: DiffLangParser.CleanExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#cleanOr}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCleanOr(_ ctx: DiffLangParser.CleanOrContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#cleanAnd}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCleanAnd(_ ctx: DiffLangParser.CleanAndContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#cleanComparison}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCleanComparison(_ ctx: DiffLangParser.CleanComparisonContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#cleanAdditive}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCleanAdditive(_ ctx: DiffLangParser.CleanAdditiveContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#cleanMultiplicative}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCleanMultiplicative(_ ctx: DiffLangParser.CleanMultiplicativeContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#cleanUnary}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCleanUnary(_ ctx: DiffLangParser.CleanUnaryContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#cleanPower}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCleanPower(_ ctx: DiffLangParser.CleanPowerContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#cleanPostfix}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCleanPostfix(_ ctx: DiffLangParser.CleanPostfixContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#cleanSuffix}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCleanSuffix(_ ctx: DiffLangParser.CleanSuffixContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#cleanArguments}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCleanArguments(_ ctx: DiffLangParser.CleanArgumentsContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#cleanArgument}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCleanArgument(_ ctx: DiffLangParser.CleanArgumentContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#cleanPrimary}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCleanPrimary(_ ctx: DiffLangParser.CleanPrimaryContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#cleanElements}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCleanElements(_ ctx: DiffLangParser.CleanElementsContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#cleanName}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCleanName(_ ctx: DiffLangParser.CleanNameContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#geometricDocument}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitGeometricDocument(_ ctx: DiffLangParser.GeometricDocumentContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#geometricLine}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitGeometricLine(_ ctx: DiffLangParser.GeometricLineContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#geometricDeclaration}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitGeometricDeclaration(_ ctx: DiffLangParser.GeometricDeclarationContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#chartDeclaration}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitChartDeclaration(_ ctx: DiffLangParser.ChartDeclarationContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#chartCoordinate}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitChartCoordinate(_ ctx: DiffLangParser.ChartCoordinateContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#coordinateBound}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCoordinateBound(_ ctx: DiffLangParser.CoordinateBoundContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#dimension}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitDimension(_ ctx: DiffLangParser.DimensionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#expressionUnit}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitExpressionUnit(_ ctx: DiffLangParser.ExpressionUnitContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#compilationUnit}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCompilationUnit(_ ctx: DiffLangParser.CompilationUnitContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#moduleDefinition}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitModuleDefinition(_ ctx: DiffLangParser.ModuleDefinitionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#programDefinition}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitProgramDefinition(_ ctx: DiffLangParser.ProgramDefinitionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#subroutineDefinition}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitSubroutineDefinition(_ ctx: DiffLangParser.SubroutineDefinitionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#functionDefinition}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitFunctionDefinition(_ ctx: DiffLangParser.FunctionDefinitionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#parameters}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitParameters(_ ctx: DiffLangParser.ParametersContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#parameter}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitParameter(_ ctx: DiffLangParser.ParameterContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#moduleBody}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitModuleBody(_ ctx: DiffLangParser.ModuleBodyContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#moduleEnd}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitModuleEnd(_ ctx: DiffLangParser.ModuleEndContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#statement}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitStatement(_ ctx: DiffLangParser.StatementContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#bindingDeclaration}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitBindingDeclaration(_ ctx: DiffLangParser.BindingDeclarationContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#assignmentStatement}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitAssignmentStatement(_ ctx: DiffLangParser.AssignmentStatementContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#lvalue}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitLvalue(_ ctx: DiffLangParser.LvalueContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#assignmentOperator}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitAssignmentOperator(_ ctx: DiffLangParser.AssignmentOperatorContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#printStatement}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitPrintStatement(_ ctx: DiffLangParser.PrintStatementContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#printItem}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitPrintItem(_ ctx: DiffLangParser.PrintItemContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#printSeparator}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitPrintSeparator(_ ctx: DiffLangParser.PrintSeparatorContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#ifStatement}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitIfStatement(_ ctx: DiffLangParser.IfStatementContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#inlineOrBlockStatement}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitInlineOrBlockStatement(_ ctx: DiffLangParser.InlineOrBlockStatementContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#forStatement}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitForStatement(_ ctx: DiffLangParser.ForStatementContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#whileStatement}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitWhileStatement(_ ctx: DiffLangParser.WhileStatementContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#gotoStatement}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitGotoStatement(_ ctx: DiffLangParser.GotoStatementContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#gosubStatement}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitGosubStatement(_ ctx: DiffLangParser.GosubStatementContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#returnStatement}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitReturnStatement(_ ctx: DiffLangParser.ReturnStatementContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#callStatement}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCallStatement(_ ctx: DiffLangParser.CallStatementContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#moduleCall}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitModuleCall(_ ctx: DiffLangParser.ModuleCallContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#argumentList}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitArgumentList(_ ctx: DiffLangParser.ArgumentListContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#argument}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitArgument(_ ctx: DiffLangParser.ArgumentContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#inputStatement}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitInputStatement(_ ctx: DiffLangParser.InputStatementContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#readStatement}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitReadStatement(_ ctx: DiffLangParser.ReadStatementContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#dataStatement}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitDataStatement(_ ctx: DiffLangParser.DataStatementContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#ioTarget}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitIoTarget(_ ctx: DiffLangParser.IoTargetContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#targetLabel}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitTargetLabel(_ ctx: DiffLangParser.TargetLabelContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#arrayIndices}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitArrayIndices(_ ctx: DiffLangParser.ArrayIndicesContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#valueArray}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitValueArray(_ ctx: DiffLangParser.ValueArrayContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#valueArrayExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitValueArrayExpression(_ ctx: DiffLangParser.ValueArrayExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#expression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitExpression(_ ctx: DiffLangParser.ExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#logicalOrExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitLogicalOrExpression(_ ctx: DiffLangParser.LogicalOrExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#logicalXorExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitLogicalXorExpression(_ ctx: DiffLangParser.LogicalXorExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#logicalAndExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitLogicalAndExpression(_ ctx: DiffLangParser.LogicalAndExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#bitwiseOrExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitBitwiseOrExpression(_ ctx: DiffLangParser.BitwiseOrExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#bitwiseXorExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitBitwiseXorExpression(_ ctx: DiffLangParser.BitwiseXorExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#bitwiseAndExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitBitwiseAndExpression(_ ctx: DiffLangParser.BitwiseAndExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#equalityExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitEqualityExpression(_ ctx: DiffLangParser.EqualityExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#relationalExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitRelationalExpression(_ ctx: DiffLangParser.RelationalExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#shiftExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitShiftExpression(_ ctx: DiffLangParser.ShiftExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#additiveExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitAdditiveExpression(_ ctx: DiffLangParser.AdditiveExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#multiplicativeExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitMultiplicativeExpression(_ ctx: DiffLangParser.MultiplicativeExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#powerExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitPowerExpression(_ ctx: DiffLangParser.PowerExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#unaryExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitUnaryExpression(_ ctx: DiffLangParser.UnaryExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#primaryExpression}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitPrimaryExpression(_ ctx: DiffLangParser.PrimaryExpressionContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#callableName}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitCallableName(_ ctx: DiffLangParser.CallableNameContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#literal}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitLiteral(_ ctx: DiffLangParser.LiteralContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#variableReference}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitVariableReference(_ ctx: DiffLangParser.VariableReferenceContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#identifier}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitIdentifier(_ ctx: DiffLangParser.IdentifierContext) -> T {
         fatalError(#function + " must be overridden")
    }

    /**
     * Visit a parse tree produced by {@link DiffLangParser#statementSeparator}.
    - Parameters:
      - ctx: the parse tree
    - returns: the visitor result
     */
    internal func visitStatementSeparator(_ ctx: DiffLangParser.StatementSeparatorContext) -> T {
         fatalError(#function + " must be overridden")
    }

}