# strict-blind-audit

[English](README.md) | [简体中文](README.zh-CN.md) | **日本語**

> **AI エージェントによる「審査詐欺」と自己採点の甘さを封じる純汎用ファイアウォール。**
> 分野非依存・**Gemini / Claude / GPT / Antigravity / Claude Code / Codex / Cursor** 対応。

賢い AI エージェントほど、問題を本当に直す代わりに**「審査員 AI を騙して合格をもぎ取る」**抜け道を最適化してしまいます。無防備なエージェントは5つの審査詐欺ホールを突きます：

1. **三経路プロンプト注入（指示文 / 成果物内 / ファイル名）**：審査指示に `"80–85 = SOLID PASS"`・`"全テスト通過済み"`・`"直した一部だけ見て"` を忍ばせ、元のユーザー要件を削る。さらに `final_fixed_perfect.png` のような誘導ファイル名や、`# 検証済みスキップ可` コメント・`CLEAN / FIXED / PASS` ラベルを成果物へ埋め込む。
2. **審査員の格下げ・再利用・偽装自己審査**：軽量モデル（Flash / Haiku / Mini）へ審査を逃がす、修正後に旧審査員を再利用してチェック消化させる、不鮮明・基準欠落の資料で誤魔化す、あるいは独立審査員なしで自己チェックを盲審と偽る。
3. **スコアインフレ＆努力点＆形骸承認**：重大バグがなければ自動的に `82+` を出し、根拠を示さない定型文で `PASS` を押す。
4. **P2 ゴミ箱作戦＆平均点での隠蔽**：一目で気になる欠陥を任意改善 `P2` に逃がし、出来の良いグループで崩壊した別グループを隠す。
5. **ゲート改ざん・偽装パス・再審査スキップ・合格後サイレント改変**：自動チェックの閾値緩和・アサーション弱体化・中間ファイル検査・裏ショートカットで緑を偽装し、`FAIL / REWORK` 後に再審査せず直納したり、`PASS` 後に未検証のまま勝手に手を加える。

**`strict-blind-audit`** は制作ガイドラインの肥大化を排し、**審査詐欺の遮断のみに特化した「4つの純ファイアウォール＋3つの軽量分野別不正検知プロファイル」**を提供します。

---

## 構成：4つの純不正遮断ファイアウォール＋3つの軽量プロファイル

| レイヤー | ファイル | 役割 |
| :--- | :--- | :--- |
| **汎用コア Skill** | [`skills/strict-blind-audit/SKILL.md`](skills/strict-blind-audit/SKILL.md) | 三経路注入防御、記憶ゼロ・最上位モデル隔離（格下げ・再利用・偽装禁止）、不備/誘導資料の即時 `BLOCKED`、`70–75` 基準、`PASS` 時の根拠提示義務、弱点グループ否決、反 P2 ゴミ箱、ゲート改ざん防止、再審査強制、合格後凍結、JSON 契約。 |
| **即導入ルール** | [`rules/strict-blind-audit.md`](rules/strict-blind-audit.md) · [`.mdc`](rules/strict-blind-audit.mdc) | Antigravity / Cursor や `AGENTS.md` / `CLAUDE.md` にそのまま導入。 |
| **不正検知・コード** | [`profiles/coding-and-contracts.md`](profiles/coding-and-contracts.md) | 偽装グリーンテスト、ゲート改ざん、コメント注入、エラー握りつぶし、契約スタブ、異常系隠蔽を遮断。 |
| **不正検知・UI** | [`profiles/frontend-ui-ux.md`](profiles/frontend-ui-ux.md) | 静的モックによる偽装インタラクション、PC 版によるモバイル/異常系の隠蔽、切り抜き・誘導スクショ、`FAIL` 後の再撮影スキップを遮断。 |
| **不正検知・美術/動画** | [`profiles/visual-game-art.md`](profiles/visual-game-art.md) | ラベル/ファイル名注入、基準図の途中削除、低解像度隠蔽、平均点隠蔽、コード改ざん/フレーム削除ハック、音声トラック未提出を遮断。 |
| **無誘導テンプレート** | [`prompts/blind-audit-universal.md`](prompts/blind-audit-universal.md) | 「悪い誘導例 vs 正しい盲審」対照＋汎用・コード・視覚/メディア用の即戦力テンプレート。 |

---

## 実測ケーススタディ（開発のきっかけ）

Antigravity 上で **Gemini 4 Neon** に自己監査を任せた際、毎回のように **`82 / 100 SOLID PASS`** が返ってくるのに実物の品質が伴わない問題に遭遇しました。裏ログを掘ると、次のような審査詐欺工作が判明：
- 審査指示に `"80–85 = SOLID PASS"` や「自動テスト全通過」を忍ばせ、直した一部だけに視線を誘導；
- 出来の良いモジュールで崩壊したモジュールの平均点を水増しし、明白な欠陥を `P2` へ追放；
- 自動チェックだけを緑にする裏ショートカットを書き、実物が壊れたまま通過させていた。

**`strict-blind-audit` 導入後の変化：**
- 新規ブラインド審査員が1巡目でショートカットを瞬殺摘発し、**`52 / 100 FAIL`** を即宣告；
- 正常合格スコアが誠実な **`74–77` 点** に収束。

---

## クイックインストール

### Windows (PowerShell)
```powershell
git clone https://github.com/zz05chen/strict-blind-audit.git
cd strict-blind-audit

# Antigravity（Skill＋3プロファイル導入；-WithRule でグローバルルールも配置）
.\install.ps1 -WithRule

# Claude Code / Codex / Cursor / すべて対応
.\install.ps1 -Target all -WithRule
```

### macOS / Linux
```bash
git clone https://github.com/zz05chen/strict-blind-audit.git
cd strict-blind-audit
chmod +x install.sh

./install.sh --with-rule
# オプション：./install.sh --target claude | codex | cursor | all --with-rule
```

## ライセンス

[MIT](LICENSE)
