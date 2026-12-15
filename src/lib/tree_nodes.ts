// Estree のノードのコンストラクタ

// 基礎ノード型
export interface Node {
  type: string;
  loc: SourceLocation | null;
}

export interface SourceLocation {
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

export interface ExpressionNode extends Node {}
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

export class UnaryExpressionNode implements ExpressionNode {
  type: "UnaryExpression";
  operator: UnaryOperator;
  prefix: boolean;
  argument: ExpressionNode;
  loc: SourceLocation;
  constructor(
    operator: UnaryOperator,
    isPrefix: boolean,
    argument: ExpressionNode,
    location: SourceLocation,
  ) {
    this.type = "UnaryExpression";
    this.operator = operator;
    this.prefix = isPrefix;
    this.argument = argument;
    this.loc = location;
  }
}

type UnaryOperator = "-" | "+" | "!" | "~" | "typeof" | "void" | "delete";

export class BinaryExpressionNode implements ExpressionNode {
  type: "BinaryExpression";
  operator: BinaryOperator;
  left: ExpressionNode;
  right: ExpressionNode;
  loc: SourceLocation;
  constructor(
    operator: BinaryOperator,
    left: ExpressionNode,
    right: ExpressionNode,
    location: SourceLocation,
  ) {
    this.type = "BinaryExpression";
    this.operator = operator;
    this.left = left;
    this.right = right;
    this.loc = location;
  }
}

type BinaryOperator =
  | "=="
  | "!="
  | "==="
  | "!=="
  | "<"
  | "<="
  | ">"
  | ">="
  | "<<"
  | ">>"
  | ">>>"
  | "+"
  | "-"
  | "*"
  | "/"
  | "%"
  | "|"
  | "^"
  | "&"
  | "in"
  | "instanceof"
  | "**";

export class IfStatementNode implements StatementNode {
  type: "IfStatement";
  test: ExpressionNode;
  consequent: StatementNode;
  alternate: StatementNode | null;
  loc: SourceLocation;
  constructor(
    test: ExpressionNode,
    consequent: StatementNode,
    alternate: StatementNode | null,
    location: SourceLocation,
  ) {
    this.type = "IfStatement";
    this.test = test;
    this.consequent = consequent;
    this.alternate = alternate;
    this.loc = location;
  }
}

export class WhileStatementNode implements StatementNode {
  type: "WhileStatement";
  test: ExpressionNode;
  body: StatementNode;
  loc: SourceLocation;
  constructor(
    test: ExpressionNode,
    body: StatementNode,
    location: SourceLocation,
  ) {
    this.type = "WhileStatement";
    this.test = test;
    this.body = body;
    this.loc = location;
  }
}

export class ForStatementNode implements StatementNode {
  type: "ForStatement";
  init: VariableDeclarationNode | ExpressionNode | null;
  test: ExpressionNode | null;
  update: ExpressionNode | null;
  body: StatementNode;
  loc: SourceLocation;
  constructor(
    init: VariableDeclarationNode | ExpressionNode | null,
    test: ExpressionNode | null,
    update: ExpressionNode | null,
    body: StatementNode,
    location: SourceLocation,
  ) {
    this.type = "ForStatement";
    this.init = init;
    this.test = test;
    this.update = update;
    this.body = body;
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

export class VariableDeclarationNode implements DeclarationNode {
  type: "VariableDeclaration";
  declarations: VariableDeclaratorNode[];
  kind: "var" | "const" | "let";
  loc: SourceLocation;
  constructor(
    d: VariableDeclaratorNode[],
    kind: "var" | "const" | "let",
    location: SourceLocation,
  ) {
    this.type = "VariableDeclaration";
    this.declarations = d;
    this.kind = kind;
    this.loc = location;
  }
}

export class VariableDeclaratorNode implements Node {
  type: "VariableDeclarator";
  id: PatternNode;
  init: ExpressionNode | null;
  loc: SourceLocation;
  constructor(
    id: PatternNode,
    init: ExpressionNode | null,
    location: SourceLocation,
  ) {
    this.type = "VariableDeclarator";
    this.id = id;
    this.init = init;
    this.loc = location;
  }
}

export class AssignmentExpressionNode implements ExpressionNode {
  type: "AssignmentExpression";
  operator: "=";
  left: PatternNode | ExpressionNode;
  right: ExpressionNode;
  loc: SourceLocation;
  constructor(
    left: PatternNode | ExpressionNode,
    right: ExpressionNode,
    location: SourceLocation,
  ) {
    this.type = "AssignmentExpression";
    this.operator = "=";
    this.left = left;
    this.right = right;
    this.loc = location;
  }
}

export class MemberExpressionNode implements ExpressionNode {
  type: "MemberExpression";
  object: ExpressionNode;
  property: ExpressionNode;
  computed: boolean;
  optional: boolean;
  loc: SourceLocation;
  constructor(
    object: ExpressionNode,
    property: ExpressionNode,
    isComputed: boolean,
    isOptional: boolean,
    location: SourceLocation,
  ) {
    this.type = "MemberExpression";
    this.object = object;
    this.property = property;
    this.computed = isComputed;
    this.optional = isOptional;
    this.loc = location;
  }
}

export class CallExpressionNode implements ExpressionNode {
  type: "CallExpression";
  callee: ExpressionNode;
  arguments: ExpressionNode[];
  optional: boolean;
  loc: SourceLocation;
  constructor(
    callee: ExpressionNode,
    args: ExpressionNode[],
    isOptional: boolean,
    location: SourceLocation,
  ) {
    this.type = "CallExpression";
    this.callee = callee;
    this.arguments = args;
    this.optional = isOptional;
    this.loc = location;
  }
}

interface PatternNode extends Node {}
