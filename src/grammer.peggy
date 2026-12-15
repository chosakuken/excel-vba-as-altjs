{{
  import {
    ProgramNode,
    FunctionDeclarationNode,
    ExpressionStatementNode,
    BlockStatement,
    IdentifierNode,
    LiteralNode,
    MemberExpressionNode,
    CallExpressionNode,
    BinaryExpressionNode,
    UnaryExpressionNode,
    VariableDeclaratorNode,
    VariableDeclarationNode,
    AssignmentExpressionNode,
    IfStatementNode,
    ForStatementNode,
    WhileStatementNode,
  } from "../lib/tree_nodes.js";
  import {
    convertNumber,
    removeNullNode,
    convertJsRelationonalOperator,
    createConcatenationNode,
    createPrintNode,
    evalUpdateNode,
  } from "../lib/util.ts";
}}

// Program
program
  = proc:(attribute / procedures / nl)+ {
      const statements = removeNullNode(proc);
      return new ProgramNode(statements, location());
    }

// Attributes（エクスポートした時の先頭行無視）
attribute = _* "attribute"i [^\r\n]* br { return null; }

// procedures
procedures = subProcedure

subProcedure
  = _*
    "Sub"
    _+
    id:identifier
    _*
    "("
    _*
    ")"
    _*
    br
    stmt:statements*
    _*
    "End"
    _+
    "Sub"
    _*
    br? {
      const statements = removeNullNode(stmt);
      return new FunctionDeclarationNode(
        id,
        false,
        false,
        false,
        [],
        new BlockStatement(statements, location()),
        location(),
      );
    }

// statements
statements
  = constantDeclaration
  / variableDeclaration
  / print
  / ifStatement
  / forStatement
  / whileStatement
  / assignment
  / nl

print
  = _* "Debug.Print" _+ expr:expression _* br {
      return createPrintNode(expr, location());
    }

variableDeclaration
  = _*
    "Dim"
    _+
    head:declarator
    tail:(_* "," _* decl:declarator { return decl; })*
    _*
    br {
      const declarators = [head];
      for (const declarator of tail) {
        declarators.push(declarator);
      }
      return new VariableDeclarationNode(declarators, "let", location());
    }

constantDeclaration
  = _*
    "Const"
    _+
    head:declarator
    tail:(_* "," _* decl:declarator { return decl; })*
    _*
    br {
      const declarators = [head];
      for (const declarator of tail) {
        declarators.push(declarator);
      }
      return new VariableDeclarationNode(declarators, "const", location());
    }

declarator
  = id:identifier
    (_+ "As" _+ type)?
    value:(_* "=" _* expr:expression { return expr; })? {
      return new VariableDeclaratorNode(id, value, location());
    }

// 参考：https://learn.microsoft.com/ja-jp/office/vba/language/reference/user-interface-help/data-type-summary
type
  = "Booolean"
  / "Byte"
  / "Collection"
  / "Date"
  / "Decimal"
  / "Dictionary"
  / "Double"
  / "Integer"
  / "LongLong"
  / "LongPtr"
  / "Long"
  / "Object"
  / "Single"
  / "String"
  / "Variant"

ifStatement
  = _*
    "If"
    _+
    condition:expression
    _*
    "Then"
    _*
    br
    stmt:statements*
    elif:(
      _*
        "ElseIf"
        _+
        elifCondition:expression
        _*
        "Then"
        _*
        br
        elifStmt:statements* { return { elifCondition, elifStmt }; }
    )*
    el:(_* "Else" _* br elStmt:statements* { return elStmt; })?
    _*
    "End"
    _+
    "If"
    _*
    br {
      const elifNodes = elif.reverse();
      const alternate = elifNodes.reduce(
        (el, { elifCondition, elifStmt }) => {
          const elifStatements = removeNullNode(elifStmt);
          return new IfStatementNode(
            elifCondition,
            new BlockStatement(elifStatements, location()),
            el,
            location(),
          );
        },
        el ? new BlockStatement(removeNullNode(el), location()) : null,
      );
      const statements = removeNullNode(stmt);
      return new IfStatementNode(
        condition,
        new BlockStatement(statements, location()),
        alternate,
        location(),
      );
    }

whileStatement
  = _*
    "Do"
    _+
    "While"
    _+
    condition:expression
    _*
    br
    stmt:statements*
    _*
    "Loop"
    _*
    br {
      const statements = removeNullNode(stmt);
      return new WhileStatementNode(
        condition,
        new BlockStatement(statements),
        location(),
      );
    }

forStatement
  = _*
    "For"
    _+
    id:identifier
    _*
    "="
    _*
    start:expression
    _+
    "To"
    _+
    end:expression
    step:(_+ "Step" _+ stepExpr:expression { return stepExpr; })?
    _*
    br
    stmt:statements*
    _*
    "Next"
    (_+ identifier)?
    _*
    br {
      const statements = removeNullNode(stmt);
      const stepNode = evalUpdateNode(id, step, location());
      return new ForStatementNode(
        new AssignmentExpressionNode(id, start, location()),
        new BinaryExpressionNode(stepNode.value >= 0 ? "<=" : ">=", id, end),
        stepNode.expr,
        new BlockStatement(statements, location()),
        location(),
      );
    }

assignment
  = _* id:identifier _* "=" _* expr:expression _* br {
      return new ExpressionStatementNode(
        new AssignmentExpressionNode(id, expr, location()),
        location(),
      );
    }

// Expression
expression = logicalXOR

logicalXOR
  = left:logicalOR tail:(_+ "Xor" _+ right:logicalOR { return right; })* {
      return tail.reduce((left, right) => {
        return new BinaryExpressionNode("^", left, right, location());
      }, left);
    }

logicalOR
  = left:logicalAND tail:(_+ "Or" _+ right:logicalAND { return right; })* {
      return tail.reduce((left, right) => {
        return new BinaryExpressionNode("||", left, right, location());
      }, left);
    }

logicalAND
  = left:logicalNot tail:(_+ "And" _+ right:logicalNot { return right; })* {
      return tail.reduce((left, right) => {
        return new BinaryExpressionNode("&&", left, right, location());
      }, left);
    }

logicalNot
  = "Not" _+ expr:logicalNot {
      return new UnaryExpressionNode("!", true, expr, location());
    }
  / relational

relational
  = left:concatenation
    tail:(
      _+ op:("=" / "<=" / ">=" / "<>" / "<" / ">") _+ right:concatenation {
          return { op, right };
        }
    )* {
      return tail.reduce((left, { op, right }) => {
        const operator = convertJsRelationonalOperator(op);
        return new BinaryExpressionNode(operator, left, right, location());
      }, left);
    }

concatenation
  = left:(additive / string)
    tail:(_+ "&" _+ right:(additive / string) { return right; })* {
      return createConcatenationNode(left, tail, location());
    }

additive
  = left:modulus
    tail:(_* op:("+" / "-") _* right:modulus { return { op, right }; })* {
      return tail.reduce((left, { op, right }) => {
        return new BinaryExpressionNode(op, left, right, location());
      }, left);
    }

modulus
  = left:multiplicative
    tail:(_+ "Mod" _+ right:multiplicative { return right; })* {
      return tail.reduce((left, right) => {
        return new BinaryExpressionNode("%", left, right, location());
      }, left);
    }

multiplicative
  = left:unary
    tail:(_* op:("*" / "/") _* right:unary { return { op, right }; })* {
      return tail.reduce((left, { op, right }) => {
        return new BinaryExpressionNode(op, left, right, location());
      }, left);
    }

unary
  = "-" _* expr:unary {
      return new UnaryExpressionNode("-", true, expr, location());
    }
  / exponation

exponation
  = left:primary tail:(_+ "^" _+ right:primary { return right; })* {
      return tail.reduce((left, right) => {
        return new BinaryExpressionNode("**", left, right, location());
      }, left);
    }

primary
  = "(" _* expr:logicalXOR _* ")" { return expr; }
  / boolean
  / number
  / identifier

// 識別子（参考：https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Lexical_grammar#identifiers)
identifier
  = str:$([$_\p{ID_Start}] [$\p{ID_Continue}]*) {
      return new IdentifierNode(str.toLowerCase(), location());
    }

boolean
  = val:("True" / "False") ![$\p{ID_Continue}] {
      const value = val === "True";
      return new LiteralNode(value, location());
    }

string = "\"" val:$[^"]* "\"" { return new LiteralNode(val, location()); }

number
  = val:($[0-9]+ $("." [0-9]+)?) {
      const value = convertNumber(val);
      return new LiteralNode(value, location());
    }

// 空白・改行
nl
  = _* br { return null; } // 空行

ws = (_ / br)*

_
  = "'" [^\r\n]*
  / [ \t]+

br = [\r\n]+
