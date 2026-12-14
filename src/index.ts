#!/usr/bin/env node

import { Command, type OptionValues } from "commander";
import consola from "consola";
import { readFile, writeFile } from "node:fs/promises";
import { parse } from "./generated/parser.js";
import { generate, type Node } from "astring";
import path from "node:path";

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
const parseSource = (name: string, source: string) => {
  const estree = (() => {
    try {
      const tree = parse(source, { grammarSource: name });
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
// コードの書き込み
const writeCode = async (path: string, code: string) => {
  try {
    await writeFile(path, code);
  } catch (e) {
    consola.fail(`failed to write '${path}'`);
    consola.error(`${e}`);
    process.exit(1);
  }
  consola.success(`wrote '${path}' done`);
};
// CLI コマンドの設定
cmd
  .description("Excel VBA as altjs transpiler")
  .argument("<source>", "Source File Path")
  .option("--dump", "ESTree dump", false)
  .option("-o, --output <outFile>", "output file", "output.js")
  .action(async (srcPath: string, options: OptionValues) => {
    const source = await readPath(srcPath);
    const estree = parseSource(path.basename(srcPath), source);
    if (options.dump) {
      consola.log(JSON.stringify(estree, null, 2));
    } else {
      const esCode = generateCode(estree);
      await writeCode(options.output, esCode);
    }
  });

// コマンド起動
cmd.parseAsync();
