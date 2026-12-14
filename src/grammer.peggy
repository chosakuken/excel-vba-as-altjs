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
expression = literal

// 識別子（参考：https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Lexical_grammar#identifiers)
identifier
  = str:$([$_\p{ID_Start}] [$\p{ID_Continue}]*) {
      return new IdentifierNode(str, location());
    }

// Literal
literal
  = boolean
  / number
  / string

boolean
  = val:("True" / "False") {
      const value = val === "True";
      return new LiteralNode(value, location());
    }

string = "\"" val:$[^"]* "\"" { return new LiteralNode(val, location()); }

number
  = val:("-"? $[0-9]+ $("." [0-9]+)?) {
      const value = convertNumber(val);
      return new LiteralNode(value, location());
    }

// 空白・改行
nl
  = _* br { return null; } // 空行

ws = (_ / br)*

_ = [ \t]+

br = [\r\n]+
