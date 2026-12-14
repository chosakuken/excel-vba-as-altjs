import { type Node } from "./tree_nodes.js";

export function convertNumber(str: (string | null)[]) {
  return parseFloat(str.join(""));
}

export function removeNullNode(nodeArray: (Node | null)[]) {
  return nodeArray.filter((node) => node !== null);
}
