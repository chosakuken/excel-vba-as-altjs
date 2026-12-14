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
  } from "../lib/tree_nodes.js";
  import {
    convertNumber,
    removeNullNode,
    convertJsRelationonalOperator,
  } from "../lib/util.ts";
}}

// Program
program
  = proc:(procedures / nl)+ {
      const statements = removeNullNode(proc);
      return new ProgramNode(statements, location());
    }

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
        new BlockStatement(statements),
        location(),
      );
    }

// statements
statements
  = constantDeclaration
  / variableDeclaration
  / print
  / assignment
  / nl

print
  = _* "Debug.Print" _+ expr:expression _* br {
      return new ExpressionStatementNode(
        new CallExpressionNode(
          new MemberExpressionNode(
            new IdentifierNode("console", location()),
            new IdentifierNode("log", location()),
            false,
            false,
            location(),
          ),
          [expr],
          false,
          location(),
        ),
        location(),
      );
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
      return tail.reduce((left, right) => {
        return new CallExpressionNode(
          new MemberExpressionNode(
            new CallExpressionNode(
              new IdentifierNode("String", location()),
              [left],
              false,
              location(),
            ),
            new IdentifierNode("concat", location()),
            false,
            false,
          ),
          [right],
          false,
          location(),
        );
      }, left);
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

_ = [ \t]+

br = [\r\n]+
