charter: v2

# P0-VER-20: Scan for a mature open Xhosa morphological analyser (2027-01-02)

Claim: `docs/source/CURRICULUM.md:461`. The kit keeps the analyser disabled (`tools/content_engine/kits/xh/sources.yaml:37`). Nine web searches, plus direct reads of the GitHub, PyPI, Hugging Face and SADiLaR records found. No tool was run. Scores are the authors' own and use different metrics.

## Candidates

| Candidate | Licence | Last release | Xhosa coverage |
|---|---|---|---|
| [ctextcore](https://pypi.org/project/ctextcore/) (CTexT, `tech='morph'`) | Apache-2.0 for the package; unknown for the separately downloaded models | 2026-08-03 (v1.0.1) | Full analysis: canonical morphemes with tags. Needs Java 17. [CTexT docs](https://hlt.nwu.ac.za/docs/help/morphological-analyser.htm) cite 93.83% from the 2021 paper. |
| [Core technologies for conjunctively written South African languages](https://hdl.handle.net/20.500.12185/548) (Du Toit & Puttkammer) | CC BY 4.0 per the [paper](https://doi.org/10.3390/info12120520); the catalogue record lists none | 2021-03-31 | Full analysis in a GUI bundle. Trained on about 50,000 government-domain tokens. Reported 93.83% overall, 94.13% word-level decomposition. |
| [NCHLT isiXhosa Morphological Decomposer](https://hdl.handle.net/20.500.12185/311) | CC BY 2.5 ZA | 2014-05-30 | Decomposition only. 84.66% as cited in the 2021 paper. |
| [BantuMorph v7](https://huggingface.co/thiomi/bantumorph-v7) | Apache-2.0 | unknown (repo updated 2026-05-03) | One of 16 languages: lemma, features, segmentation, noun class. The model card says Xhosa has less data and tends to underperform. |
| [MORPH_SEGMENT](https://github.com/TumiMoeng/MORPH_SEGMENT) (UCT) | MIT | unknown (last push 2026-02-12) | Research code for segmentation only, Nguni languages. |
| [MORPH_SEGMENT2](https://github.com/darthskyy/MORPH_SEGMENT2) (UCT) | unknown | unknown (last push 2022-11-11) | Student research code for canonical segmentation, Nguni languages. |
| [MORPH_PARSE](https://github.com/darthskyy/MORPH_PARSE) | unknown (copyright notice only) | unknown (last push 2025-10-08) | Research code. The [2025 paper](https://aclanthology.org/2025.africanlp-1.31/) reports up to 93.1 micro F1 on predicted segments. |
| [lute-xhosa](https://github.com/graciax452/lute-xhosa) | unknown | unknown (last push 2026-07-24) | Partial splitting for Lute3. Lacks the `-ile` perfect, verb extensions and future tense. |
| [sisekoreggie/Morphological-Analyser](https://github.com/sisekoreggie/Morphological-Analyser) | unknown | unknown (last push 2017-10-05) | SFST files for nouns, verbs, pronouns and other classes. No evaluation found. |
| [XhosMorph](https://github.com/kipprice/morphological-analyzer) (kipprice) | unknown | unknown (files dated 2011-08) | XFST files. No evaluation found. |
| [XhoMorph](https://hdl.handle.net/10500/21731) (Unisa) | unknown | unknown | Prototype bootstrapped from ZulMorph; 72.48% of 7,423 types in [2009](https://aclanthology.org/W09-0714/). No download found. |

## Verdict

An open candidate was found: the CTexT/SADiLaR two-tier analyser. It is packaged, published and reports high in-domain accuracy. Maturity for LingAfriq is not confirmed: the evaluation is on government text, the ctextcore model licence is unclear, and the bundled test output tags `WENA` as `WEN[Abbr]-A[Foreign]`. The other candidates are segmenters, partial tools, research code or unlicensed. Before enabling the kit analyser, confirm the model licence with CTexT and test it on learner text.

## Search log

| # | Query | Found |
|---|---|---|
| S1 | isiXhosa morphological analyser open source | ctextcore, NCHLT decomposer, XhosMorph |
| S2 | SADiLaR repo.sadilar.org isiXhosa morphological analyser | Du Toit & Puttkammer 2021 |
| S3 | Xhosa finite-state morphological analyzer Foma xfst github | sisekoreggie, ZulMorph bootstrapping papers |
| S4 | repo.sadilar.org "Morphological analyser for isiXhosa" du Toit Puttkammer | 2021 catalogue entry |
| S5 | lanfrica Xhosa morphological analyser | Repeats only |
| S6 | XhoMorph Xhosa morphological analyser Bosch Pretorius download licence | XhoMorph papers, no download |
| S7 | neural morphological analysis isiXhosa Nguni github 2025 2026 | MORPH_* repos, BantuMorph |
| S8 | isiXhosa morphological analyser 2024 2025 SADiLaR-II Gaustad McKellar | Annotated corpus only |
| S9 | ctextcore models licence download CTexT core technologies license | No model licence; an undated third-party copy of non-commercial CTexT terms |
