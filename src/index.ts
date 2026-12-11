import { Command } from "commander";
import consola from "consola";
import { readFile } from "node:fs/promises";
import { parse } from "./generated/parser.js";
import { generate } from "astring";

const cmd = new Command();

// CLI コマンドの設定
cmd
  .description("Excel VBA as altjs transpiler")
  .argument("<source>", "Source File Path")
  .action(async (srcPath: string) => {
    // ファイルの読込
    const srcData = await (async () => {
      try {
        const data = await readFile(srcPath, "utf-8");
        return data;
      } catch {
        consola.error(`'${srcPath}' can't read`);
        process.exit(1);
      }
    })();
    consola.success(`read '${srcPath}'`);
    // ファイルのパース処理
    const estree = (() => {
      try {
        const tree = parse(srcData);
        return tree;
      } catch (e) {
        consola.error(`${e}`);
        process.exit(1);
      }
    })();
    consola.success(`parse done`);
    // JS ソース生成
    const esSource = (() => {
      try {
        const source = generate(estree);
        return source;
      } catch (e) {
        consola.error(`${e}`);
        process.exit(1);
      }
    })();
    consola.success(`transplie done`);
    // 生成後処理（現在は出力）
    consola.log(esSource);
  });

// コマンド起動
cmd.parseAsync();
