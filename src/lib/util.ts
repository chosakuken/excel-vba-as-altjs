import { generate } from "astring";
import {
  AssignmentExpressionNode,
  BinaryExpressionNode,
  CallExpressionNode,
  ExpressionStatementNode,
  IdentifierNode,
  LiteralNode,
  MemberExpressionNode,
  type ExpressionNode,
  type Node,
  type SourceLocation,
} from "./tree_nodes.js";

export function convertNumber(str: (string | null)[]) {
  return parseFloat(str.join(""));
}

export function removeNullNode(nodeArray: (Node | null)[] | null) {
  if (nodeArray === null) {
    return [];
  }
  return nodeArray.filter((node) => node !== null);
}

export function convertJsRelationonalOperator(
  op: "=" | "<=" | ">=" | "<>" | "<" | ">",
) {
  switch (op) {
    case "<":
      return "<";
    case "<=":
      return "<=";
    case "=":
      return "===";
    case ">=":
      return ">=";
    case "<>":
      return "!==";
    case ">":
      return ">";
  }
}

// ノード構築お助け関数
export function createConcatenationNode(
  left: ExpressionNode,
  tail: ExpressionNode[],
  location: SourceLocation,
) {
  return tail.reduce((left, right) => {
    return new CallExpressionNode(
      new MemberExpressionNode(
        new CallExpressionNode(
          new IdentifierNode("String", location),
          [left],
          false,
          location,
        ),
        new IdentifierNode("concat", location),
        false,
        false,
        location,
      ),
      [right],
      false,
      location,
    );
  }, left);
}

export function createPrintNode(
  expr: ExpressionNode,
  location: SourceLocation,
) {
  return new ExpressionStatementNode(
    new CallExpressionNode(
      new MemberExpressionNode(
        new IdentifierNode("console", location),
        new IdentifierNode("log", location),
        false,
        false,
        location,
      ),
      [expr],
      false,
      location,
    ),
    location,
  );
}

export function evalUpdateNode(
  id: IdentifierNode,
  step: ExpressionNode | null,
  location: SourceLocation,
) {
  const stepValue = step ? new Function(`return ${generate(step)}`)() : 1;
  if (stepValue >= 0) {
    return {
      value: stepValue,
      expr: new AssignmentExpressionNode(
        id,
        new BinaryExpressionNode(
          "+",
          id,
          new LiteralNode(stepValue, location),
          location,
        ),
        location,
      ),
    };
  } else {
    return {
      value: stepValue,
      expr: new AssignmentExpressionNode(
        id,
        new BinaryExpressionNode(
          "-",
          id,
          new LiteralNode(stepValue * -1, location),
          location,
        ),
        location,
      ),
    };
  }
}
