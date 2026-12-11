import { Command } from "commander";
import consola from "consola";
import { readFile } from "node:fs/promises";
import { parse } from "./generated/parser.js";
import { generate, type Node } from "astring";

const cmd = new Command();

// 各工程の関数（将来的に切り出すかも）
// パスから内容を読みだす
const readPath = async (path: string) => {
  const resultSource = await (async () => {
    try {
      const source = await readFile(path, "utf-8");
      return source;
    } catch {
      consola.error(`'${path}' can't read`);
      process.exit(1);
    }
  })();
  consola.success(`read '${path}'`);
  return resultSource;
};
// ソースコードのパース
const parseSource = (source: string) => {
  const estree = (() => {
    try {
      const tree = parse(source);
      return tree;
    } catch (e) {
      consola.fail(`parse error`);
      consola.error(`${e}`);
      process.exit(1);
    }
  })();
  consola.success(`parse done`);
  return estree;
};
// コードの生成
const generateCode = (root: Node) => {
  const generated = (() => {
    try {
      const source = generate(root);
      return source;
    } catch (e) {
      consola.fail(`generator error`);
      consola.error(`${e}`);
      process.exit(1);
    }
  })();
  consola.success(`generate done`);
  return generated;
};
// CLI コマンドの設定
cmd
  .description("Excel VBA as altjs transpiler")
  .argument("<source>", "Source File Path")
  .action(async (srcPath: string) => {
    const source = await readPath(srcPath);
    const estree = parseSource(source);
    // JS ソース生成
    const esCode = generateCode(estree);
    // 生成後処理（現在は出力）
    consola.log(esCode);
  });

// コマンド起動
cmd.parseAsync();
