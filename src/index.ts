import { Command } from "commander";
import consola from "consola";
import { readFile } from "node:fs/promises";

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
        // （良くないが）ファイルがなかったとして終了
        process.exit(1);
      }
    })();
    // ファイルの出力
    console.log(srcData);
  });

// コマンド起動
cmd.parseAsync();
