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
  } from "../lib/tree_nodes.js";
  import { convertNumber, removeNullNode } from "../lib/util.ts";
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
  / nl

// Expression
expression
  = logicalXOR
  / concatenation

logicalXOR
  = left:logicalOR tail:(_+ "Xor" _+ right:logicalOR { return right; })* {
      // logical xor
    }

logicalOR
  = left:logicalAND tail:(_+ "Or" _+ right:logicalAND { return right; })* {
      // logical and
    }

logicalAND
  = left:logicalNot tail:(_+ "And" _+ right:logicalNot { return right; })* {
      // logical Not
    }

logicalNot = "Not" _+ expr:logicalNot {
  // not
} / relational

relational
  = left:additive
    tail:(
      _+
        op:("=" / "<=" / ">=" / "<>" / "<" / ">" / "Like" / "Is")
        _+
        right:additive { return { op, right }; }
    )* { 
      // relational 
      }

concatenation
  = left:(additive / string)
    tail:(_+ "&" _+ right:(additive / string) { return right; })* {
      // concatenation
    }

additive
  = left:modulus
    tail:(_* op:("+" / "-") _* right:modulus { return { op, right }; })* {
      // additive
    }

modulus
  = left:multiplicative
    tail:(_+ "Mod" _+ right:multiplicative { return right; })* { 
      // mod 
      }

multiplicative
  = left:unary
    tail:(
      _* op:("*" / "/") _* right:multiplicative { return { op, right }; }
    )* { 
      // mul 
      }

unary = "-" _* expr:unary {
  // unary
} / exponation

exponation
  = left:primary tail:(_+ "^" _+ right:primary { return right; })* { 
    // exp 
    }

primary
  = "(" _* expr:logicalXOR _* ")" { return expr; }
  / boolean
  / number

// 識別子（参考：https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Lexical_grammar#identifiers)
identifier
  = str:$([$_\p{ID_Start}] [$\p{ID_Continue}]*) {
      return new IdentifierNode(str, location());
    }

boolean
  = val:("True" / "False") {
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
