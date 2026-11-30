// .typ 파일을 왼쪽에서 열면, 오른쪽에 그 파일의 Tinymist 미리보기를 자동으로 연다.
// 이 폴더의 .vscode/settings.json 에서 "jinjuWiki.autoPreview": true 일 때만 동작.
const vscode = require("vscode");
const path = require("path");

function previewTabs() {
  const tabs = [];
  for (const group of vscode.window.tabGroups.all) {
    for (const tab of group.tabs) {
      if (tab.input instanceof vscode.TabInputWebview && tab.input.viewType.includes("typst-preview")) {
        tabs.push(tab);
      }
    }
  }
  return tabs;
}

let timer;
let busy = false;

async function sync(editor) {
  if (busy || !editor) return;
  if (!vscode.workspace.getConfiguration("jinjuWiki").get("autoPreview")) return;
  if (editor.document.languageId !== "typst") return;
  if (editor.viewColumn !== vscode.ViewColumn.One) return;

  const name = path.basename(editor.document.fileName);
  const tabs = previewTabs();
  // 미리보기 탭 이름 = "파일이름.typ (Preview)"
  if (tabs.some((t) => t.label.startsWith(name + " "))) return;

  busy = true;
  try {
    if (tabs.length) await vscode.window.tabGroups.close(tabs);
    await vscode.window.showTextDocument(editor.document, vscode.ViewColumn.One);
    await vscode.commands.executeCommand("typst-preview.preview");
    // 글쓰기는 계속 왼쪽에서
    await vscode.window.showTextDocument(editor.document, vscode.ViewColumn.One);
  } catch (e) {
    console.error("[jinjuwiki-autopreview]", e);
  } finally {
    busy = false;
  }
}

function schedule(editor) {
  clearTimeout(timer);
  timer = setTimeout(() => sync(editor), 300);
}

function activate(context) {
  context.subscriptions.push(
    vscode.window.onDidChangeActiveTextEditor(schedule),
    { dispose: () => clearTimeout(timer) }
  );
  schedule(vscode.window.activeTextEditor);
}

function deactivate() {}

module.exports = { activate, deactivate };
