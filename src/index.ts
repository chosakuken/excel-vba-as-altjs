import { Command } from "commander";

const cmd = new Command();

// CLI コマンドの設定
cmd.description("Excel VBA as altjs transpiler").action(() => {
  console.log("Hello World");
});
// コマンド起動
cmd.parse();
