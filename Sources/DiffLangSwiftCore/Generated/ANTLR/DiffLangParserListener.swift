// Generated from DiffLangParser.g4 by ANTLR 4.13.2
@preconcurrency import Antlr4

/**
 * This interface defines a complete listener for a parse tree produced by
 * {@link DiffLangParser}.
 */
internal protocol DiffLangParserListener: ParseTreeListener {
    /**
     * Enter a parse tree produced by {@link DiffLangParser#geometryProgram}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterGeometryProgram(_ ctx: DiffLangParser.GeometryProgramContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#geometryProgram}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitGeometryProgram(_ ctx: DiffLangParser.GeometryProgramContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#geometrySeparator}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterGeometrySeparator(_ ctx: DiffLangParser.GeometrySeparatorContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#geometrySeparator}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitGeometrySeparator(_ ctx: DiffLangParser.GeometrySeparatorContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#geometryStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterGeometryStatement(_ ctx: DiffLangParser.GeometryStatementContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#geometryStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitGeometryStatement(_ ctx: DiffLangParser.GeometryStatementContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#openSubset}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterOpenSubset(_ ctx: DiffLangParser.OpenSubsetContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#openSubset}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitOpenSubset(_ ctx: DiffLangParser.OpenSubsetContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#chartTransition}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterChartTransition(_ ctx: DiffLangParser.ChartTransitionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#chartTransition}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitChartTransition(_ ctx: DiffLangParser.ChartTransitionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#geometryMap}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterGeometryMap(_ ctx: DiffLangParser.GeometryMapContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#geometryMap}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitGeometryMap(_ ctx: DiffLangParser.GeometryMapContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#geometryParameterList}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterGeometryParameterList(_ ctx: DiffLangParser.GeometryParameterListContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#geometryParameterList}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitGeometryParameterList(_ ctx: DiffLangParser.GeometryParameterListContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#geometryParameters}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterGeometryParameters(_ ctx: DiffLangParser.GeometryParametersContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#geometryParameters}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitGeometryParameters(_ ctx: DiffLangParser.GeometryParametersContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#geometryParameter}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterGeometryParameter(_ ctx: DiffLangParser.GeometryParameterContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#geometryParameter}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitGeometryParameter(_ ctx: DiffLangParser.GeometryParameterContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#cleanExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCleanExpression(_ ctx: DiffLangParser.CleanExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#cleanExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCleanExpression(_ ctx: DiffLangParser.CleanExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#cleanOr}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCleanOr(_ ctx: DiffLangParser.CleanOrContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#cleanOr}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCleanOr(_ ctx: DiffLangParser.CleanOrContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#cleanAnd}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCleanAnd(_ ctx: DiffLangParser.CleanAndContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#cleanAnd}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCleanAnd(_ ctx: DiffLangParser.CleanAndContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#cleanComparison}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCleanComparison(_ ctx: DiffLangParser.CleanComparisonContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#cleanComparison}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCleanComparison(_ ctx: DiffLangParser.CleanComparisonContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#cleanAdditive}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCleanAdditive(_ ctx: DiffLangParser.CleanAdditiveContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#cleanAdditive}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCleanAdditive(_ ctx: DiffLangParser.CleanAdditiveContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#cleanMultiplicative}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCleanMultiplicative(_ ctx: DiffLangParser.CleanMultiplicativeContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#cleanMultiplicative}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCleanMultiplicative(_ ctx: DiffLangParser.CleanMultiplicativeContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#cleanUnary}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCleanUnary(_ ctx: DiffLangParser.CleanUnaryContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#cleanUnary}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCleanUnary(_ ctx: DiffLangParser.CleanUnaryContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#cleanPower}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCleanPower(_ ctx: DiffLangParser.CleanPowerContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#cleanPower}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCleanPower(_ ctx: DiffLangParser.CleanPowerContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#cleanPostfix}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCleanPostfix(_ ctx: DiffLangParser.CleanPostfixContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#cleanPostfix}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCleanPostfix(_ ctx: DiffLangParser.CleanPostfixContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#cleanSuffix}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCleanSuffix(_ ctx: DiffLangParser.CleanSuffixContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#cleanSuffix}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCleanSuffix(_ ctx: DiffLangParser.CleanSuffixContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#cleanArguments}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCleanArguments(_ ctx: DiffLangParser.CleanArgumentsContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#cleanArguments}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCleanArguments(_ ctx: DiffLangParser.CleanArgumentsContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#cleanArgument}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCleanArgument(_ ctx: DiffLangParser.CleanArgumentContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#cleanArgument}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCleanArgument(_ ctx: DiffLangParser.CleanArgumentContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#cleanPrimary}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCleanPrimary(_ ctx: DiffLangParser.CleanPrimaryContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#cleanPrimary}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCleanPrimary(_ ctx: DiffLangParser.CleanPrimaryContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#cleanElements}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCleanElements(_ ctx: DiffLangParser.CleanElementsContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#cleanElements}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCleanElements(_ ctx: DiffLangParser.CleanElementsContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#cleanName}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCleanName(_ ctx: DiffLangParser.CleanNameContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#cleanName}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCleanName(_ ctx: DiffLangParser.CleanNameContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#geometricDocument}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterGeometricDocument(_ ctx: DiffLangParser.GeometricDocumentContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#geometricDocument}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitGeometricDocument(_ ctx: DiffLangParser.GeometricDocumentContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#geometricLine}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterGeometricLine(_ ctx: DiffLangParser.GeometricLineContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#geometricLine}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitGeometricLine(_ ctx: DiffLangParser.GeometricLineContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#geometricDeclaration}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterGeometricDeclaration(_ ctx: DiffLangParser.GeometricDeclarationContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#geometricDeclaration}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitGeometricDeclaration(_ ctx: DiffLangParser.GeometricDeclarationContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#chartDeclaration}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterChartDeclaration(_ ctx: DiffLangParser.ChartDeclarationContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#chartDeclaration}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitChartDeclaration(_ ctx: DiffLangParser.ChartDeclarationContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#chartCoordinate}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterChartCoordinate(_ ctx: DiffLangParser.ChartCoordinateContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#chartCoordinate}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitChartCoordinate(_ ctx: DiffLangParser.ChartCoordinateContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#coordinateBound}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCoordinateBound(_ ctx: DiffLangParser.CoordinateBoundContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#coordinateBound}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCoordinateBound(_ ctx: DiffLangParser.CoordinateBoundContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#dimension}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterDimension(_ ctx: DiffLangParser.DimensionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#dimension}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitDimension(_ ctx: DiffLangParser.DimensionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#expressionUnit}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterExpressionUnit(_ ctx: DiffLangParser.ExpressionUnitContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#expressionUnit}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitExpressionUnit(_ ctx: DiffLangParser.ExpressionUnitContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#compilationUnit}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCompilationUnit(_ ctx: DiffLangParser.CompilationUnitContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#compilationUnit}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCompilationUnit(_ ctx: DiffLangParser.CompilationUnitContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#moduleDefinition}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterModuleDefinition(_ ctx: DiffLangParser.ModuleDefinitionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#moduleDefinition}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitModuleDefinition(_ ctx: DiffLangParser.ModuleDefinitionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#programDefinition}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterProgramDefinition(_ ctx: DiffLangParser.ProgramDefinitionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#programDefinition}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitProgramDefinition(_ ctx: DiffLangParser.ProgramDefinitionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#subroutineDefinition}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterSubroutineDefinition(_ ctx: DiffLangParser.SubroutineDefinitionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#subroutineDefinition}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitSubroutineDefinition(_ ctx: DiffLangParser.SubroutineDefinitionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#functionDefinition}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterFunctionDefinition(_ ctx: DiffLangParser.FunctionDefinitionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#functionDefinition}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitFunctionDefinition(_ ctx: DiffLangParser.FunctionDefinitionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#parameters}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterParameters(_ ctx: DiffLangParser.ParametersContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#parameters}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitParameters(_ ctx: DiffLangParser.ParametersContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#parameter}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterParameter(_ ctx: DiffLangParser.ParameterContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#parameter}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitParameter(_ ctx: DiffLangParser.ParameterContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#moduleBody}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterModuleBody(_ ctx: DiffLangParser.ModuleBodyContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#moduleBody}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitModuleBody(_ ctx: DiffLangParser.ModuleBodyContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#moduleEnd}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterModuleEnd(_ ctx: DiffLangParser.ModuleEndContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#moduleEnd}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitModuleEnd(_ ctx: DiffLangParser.ModuleEndContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#statement}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterStatement(_ ctx: DiffLangParser.StatementContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#statement}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitStatement(_ ctx: DiffLangParser.StatementContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#bindingDeclaration}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterBindingDeclaration(_ ctx: DiffLangParser.BindingDeclarationContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#bindingDeclaration}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitBindingDeclaration(_ ctx: DiffLangParser.BindingDeclarationContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#assignmentStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterAssignmentStatement(_ ctx: DiffLangParser.AssignmentStatementContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#assignmentStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitAssignmentStatement(_ ctx: DiffLangParser.AssignmentStatementContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#lvalue}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterLvalue(_ ctx: DiffLangParser.LvalueContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#lvalue}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitLvalue(_ ctx: DiffLangParser.LvalueContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#assignmentOperator}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterAssignmentOperator(_ ctx: DiffLangParser.AssignmentOperatorContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#assignmentOperator}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitAssignmentOperator(_ ctx: DiffLangParser.AssignmentOperatorContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#printStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterPrintStatement(_ ctx: DiffLangParser.PrintStatementContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#printStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitPrintStatement(_ ctx: DiffLangParser.PrintStatementContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#printItem}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterPrintItem(_ ctx: DiffLangParser.PrintItemContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#printItem}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitPrintItem(_ ctx: DiffLangParser.PrintItemContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#printSeparator}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterPrintSeparator(_ ctx: DiffLangParser.PrintSeparatorContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#printSeparator}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitPrintSeparator(_ ctx: DiffLangParser.PrintSeparatorContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#ifStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterIfStatement(_ ctx: DiffLangParser.IfStatementContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#ifStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitIfStatement(_ ctx: DiffLangParser.IfStatementContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#inlineOrBlockStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterInlineOrBlockStatement(_ ctx: DiffLangParser.InlineOrBlockStatementContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#inlineOrBlockStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitInlineOrBlockStatement(_ ctx: DiffLangParser.InlineOrBlockStatementContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#forStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterForStatement(_ ctx: DiffLangParser.ForStatementContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#forStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitForStatement(_ ctx: DiffLangParser.ForStatementContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#whileStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterWhileStatement(_ ctx: DiffLangParser.WhileStatementContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#whileStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitWhileStatement(_ ctx: DiffLangParser.WhileStatementContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#gotoStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterGotoStatement(_ ctx: DiffLangParser.GotoStatementContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#gotoStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitGotoStatement(_ ctx: DiffLangParser.GotoStatementContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#gosubStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterGosubStatement(_ ctx: DiffLangParser.GosubStatementContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#gosubStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitGosubStatement(_ ctx: DiffLangParser.GosubStatementContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#returnStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterReturnStatement(_ ctx: DiffLangParser.ReturnStatementContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#returnStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitReturnStatement(_ ctx: DiffLangParser.ReturnStatementContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#callStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCallStatement(_ ctx: DiffLangParser.CallStatementContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#callStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCallStatement(_ ctx: DiffLangParser.CallStatementContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#moduleCall}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterModuleCall(_ ctx: DiffLangParser.ModuleCallContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#moduleCall}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitModuleCall(_ ctx: DiffLangParser.ModuleCallContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#argumentList}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterArgumentList(_ ctx: DiffLangParser.ArgumentListContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#argumentList}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitArgumentList(_ ctx: DiffLangParser.ArgumentListContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#argument}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterArgument(_ ctx: DiffLangParser.ArgumentContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#argument}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitArgument(_ ctx: DiffLangParser.ArgumentContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#inputStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterInputStatement(_ ctx: DiffLangParser.InputStatementContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#inputStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitInputStatement(_ ctx: DiffLangParser.InputStatementContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#readStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterReadStatement(_ ctx: DiffLangParser.ReadStatementContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#readStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitReadStatement(_ ctx: DiffLangParser.ReadStatementContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#dataStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterDataStatement(_ ctx: DiffLangParser.DataStatementContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#dataStatement}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitDataStatement(_ ctx: DiffLangParser.DataStatementContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#ioTarget}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterIoTarget(_ ctx: DiffLangParser.IoTargetContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#ioTarget}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitIoTarget(_ ctx: DiffLangParser.IoTargetContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#targetLabel}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterTargetLabel(_ ctx: DiffLangParser.TargetLabelContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#targetLabel}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitTargetLabel(_ ctx: DiffLangParser.TargetLabelContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#arrayIndices}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterArrayIndices(_ ctx: DiffLangParser.ArrayIndicesContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#arrayIndices}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitArrayIndices(_ ctx: DiffLangParser.ArrayIndicesContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#valueArray}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterValueArray(_ ctx: DiffLangParser.ValueArrayContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#valueArray}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitValueArray(_ ctx: DiffLangParser.ValueArrayContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#valueArrayExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterValueArrayExpression(_ ctx: DiffLangParser.ValueArrayExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#valueArrayExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitValueArrayExpression(_ ctx: DiffLangParser.ValueArrayExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#expression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterExpression(_ ctx: DiffLangParser.ExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#expression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitExpression(_ ctx: DiffLangParser.ExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#logicalOrExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterLogicalOrExpression(_ ctx: DiffLangParser.LogicalOrExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#logicalOrExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitLogicalOrExpression(_ ctx: DiffLangParser.LogicalOrExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#logicalXorExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterLogicalXorExpression(_ ctx: DiffLangParser.LogicalXorExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#logicalXorExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitLogicalXorExpression(_ ctx: DiffLangParser.LogicalXorExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#logicalAndExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterLogicalAndExpression(_ ctx: DiffLangParser.LogicalAndExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#logicalAndExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitLogicalAndExpression(_ ctx: DiffLangParser.LogicalAndExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#bitwiseOrExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterBitwiseOrExpression(_ ctx: DiffLangParser.BitwiseOrExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#bitwiseOrExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitBitwiseOrExpression(_ ctx: DiffLangParser.BitwiseOrExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#bitwiseXorExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterBitwiseXorExpression(_ ctx: DiffLangParser.BitwiseXorExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#bitwiseXorExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitBitwiseXorExpression(_ ctx: DiffLangParser.BitwiseXorExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#bitwiseAndExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterBitwiseAndExpression(_ ctx: DiffLangParser.BitwiseAndExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#bitwiseAndExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitBitwiseAndExpression(_ ctx: DiffLangParser.BitwiseAndExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#equalityExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterEqualityExpression(_ ctx: DiffLangParser.EqualityExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#equalityExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitEqualityExpression(_ ctx: DiffLangParser.EqualityExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#relationalExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterRelationalExpression(_ ctx: DiffLangParser.RelationalExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#relationalExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitRelationalExpression(_ ctx: DiffLangParser.RelationalExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#shiftExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterShiftExpression(_ ctx: DiffLangParser.ShiftExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#shiftExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitShiftExpression(_ ctx: DiffLangParser.ShiftExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#additiveExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterAdditiveExpression(_ ctx: DiffLangParser.AdditiveExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#additiveExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitAdditiveExpression(_ ctx: DiffLangParser.AdditiveExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#multiplicativeExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterMultiplicativeExpression(_ ctx: DiffLangParser.MultiplicativeExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#multiplicativeExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitMultiplicativeExpression(_ ctx: DiffLangParser.MultiplicativeExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#powerExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterPowerExpression(_ ctx: DiffLangParser.PowerExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#powerExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitPowerExpression(_ ctx: DiffLangParser.PowerExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#unaryExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterUnaryExpression(_ ctx: DiffLangParser.UnaryExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#unaryExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitUnaryExpression(_ ctx: DiffLangParser.UnaryExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#primaryExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterPrimaryExpression(_ ctx: DiffLangParser.PrimaryExpressionContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#primaryExpression}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitPrimaryExpression(_ ctx: DiffLangParser.PrimaryExpressionContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#callableName}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterCallableName(_ ctx: DiffLangParser.CallableNameContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#callableName}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitCallableName(_ ctx: DiffLangParser.CallableNameContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#literal}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterLiteral(_ ctx: DiffLangParser.LiteralContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#literal}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitLiteral(_ ctx: DiffLangParser.LiteralContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#variableReference}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterVariableReference(_ ctx: DiffLangParser.VariableReferenceContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#variableReference}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitVariableReference(_ ctx: DiffLangParser.VariableReferenceContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#identifier}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterIdentifier(_ ctx: DiffLangParser.IdentifierContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#identifier}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitIdentifier(_ ctx: DiffLangParser.IdentifierContext)
    /**
     * Enter a parse tree produced by {@link DiffLangParser#statementSeparator}.
     - Parameters:
       - ctx: the parse tree
     */
    func enterStatementSeparator(_ ctx: DiffLangParser.StatementSeparatorContext)
    /**
     * Exit a parse tree produced by {@link DiffLangParser#statementSeparator}.
     - Parameters:
       - ctx: the parse tree
     */
    func exitStatementSeparator(_ ctx: DiffLangParser.StatementSeparatorContext)
}