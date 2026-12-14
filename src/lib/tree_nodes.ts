// Estree のノードのコンストラクタ

// 基礎ノード型
export interface Node {
  type: string;
  loc: SourceLocation | null;
}

interface SourceLocation {
  source: string | null;
  start: Position;
  end: Position;
}

interface Position {
  line: number; // >= 1
  column: number; // >= 0
}

export class ProgramNode implements Node {
  type: "Program";
  body: StatementNode[];
  loc: SourceLocation | null;
  constructor(statements: StatementNode[], location: SourceLocation) {
    this.type = "Program";
    this.body = statements;
    this.loc = location;
  }
}

interface ExpressionNode extends Node {}
interface StatementNode extends Node {}

export class ExpressionStatementNode implements StatementNode {
  type: "ExpressionStatement";
  expression: ExpressionNode;
  loc: SourceLocation;
  constructor(expression: ExpressionNode, location: SourceLocation) {
    this.type = "ExpressionStatement";
    this.expression = expression;
    this.loc = location;
  }
}

export class IdentifierNode implements ExpressionNode, PatternNode {
  type: "Identifier";
  name: string;
  loc: SourceLocation;
  constructor(name: string, location: SourceLocation) {
    this.type = "Identifier";
    this.name = name;
    this.loc = location;
  }
}

export class LiteralNode implements ExpressionNode {
  type: "Literal";
  value: string | boolean | null | number;
  loc: SourceLocation;
  constructor(
    value: string | boolean | null | number,
    location: SourceLocation,
  ) {
    this.type = "Literal";
    this.value = value;
    this.loc = location;
  }
}

interface DeclarationNode extends StatementNode {}

export class BlockStatement implements StatementNode {
  type: "BlockStatement";
  body: StatementNode[];
  loc: SourceLocation;
  constructor(body: StatementNode[], location: SourceLocation) {
    this.type = "BlockStatement";
    this.body = body;
    this.loc = location;
  }
}

export class FunctionDeclarationNode implements DeclarationNode {
  type: "FunctionDeclaration";
  id: IdentifierNode;
  expression: boolean;
  generator: boolean;
  async: boolean;
  params: PatternNode[];
  body: BlockStatement;
  loc: SourceLocation;
  constructor(
    id: IdentifierNode,
    isExpression: boolean,
    isGenerator: boolean,
    isAsync: boolean,
    params: PatternNode[],
    body: BlockStatement,
    location: SourceLocation,
  ) {
    this.type = "FunctionDeclaration";
    this.id = id;
    this.expression = isExpression;
    this.generator = isGenerator;
    this.async = isAsync;
    this.params = params;
    this.body = body;
    this.loc = location;
  }
}

interface PatternNode extends Node {}
