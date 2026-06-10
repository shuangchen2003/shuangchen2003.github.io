---
name: project-page-workflow
description: Use this skill when creating, rewriting, or polishing project pages for this Jekyll homepage from local drafts, papers, repositories, PDFs, screenshots, and project assets. It guides Codex and compatible coding agents through gathering source material, writing `_projects/*.md` front matter and prose, handling paper figures, adjusting project-page layout only when needed, and validating the generated site.
---

# Project Page Workflow

## Overview

Use this skill to turn private project drafts into polished public project pages in this Jekyll homepage repository.

Treat `local/` as private working material. It is excluded from Jekyll publishing by `_config.yml`, so do not move uncertain, private, or user-marked non-public details into `_projects/`.

## Inputs To Check

Start from the local draft, usually:

```text
local/<project>.md
```

Look for:

- paper, code, demo, or project links
- project period
- project status, such as submitted, accepted, open source, internal, or ongoing
- role and contribution wording
- preferred emphasis, such as method design, engineering, experiments, analysis, or deployment
- information that should not be public
- usable paper figures, screenshots, demos, or other visual assets

If key information is missing, add a short "needs clarification" note to the local draft or report the gap to the user. Do not fill public fields with guesses.

## Research Flow

Read the local draft first, then inspect public sources as needed:

- paper homepage or arXiv page
- repository README and release notes
- demo page, documentation, or public project page
- arXiv LaTeX source when an arXiv link is available; use it to recover exact figure captions, section structure, method names, tables, and bibliography metadata before falling back to PDF extraction
- paper PDF when figures or exact experimental claims are needed

Build a working understanding of:

- the problem the project solves
- the core method or system contribution
- the models, tasks, datasets, or environments used in evaluation
- which metrics and claims are safe to publish
- which links should appear near the page title

When public sources and the local draft conflict, prefer conservative wording and flag the conflict.

## Create Or Update The Page

Create or edit:

```text
_projects/<project>.md
```

Use this front matter shape unless the existing project pages establish a different local pattern:

```yaml
---
title: "Short title"
subtitle: "One-sentence positioning"
period: "YYYY.MM - YYYY.MM"
role: "Role summary"
status: "Public status"
sort_order: 1
tags:
  - "Tag"
summary: "Brief project summary."
problem: "Problem definition."
approach: "Approach summary."
impact: "Results, impact, or takeaway."
links:
  - label: "Paper"
    url: "..."
  - label: "Code"
    url: "..."
---
```

Keep public prose clear, specific, and modest. Avoid overstating personal contribution unless the draft explicitly asks for it. Do not expose internal project details, private reviewer status, unpublished numbers, or non-public collaborators without confirmation.

## Body Structure

Prefer a compact narrative structure:

- Background
- Method or system design
- Experiments or evaluation
- Open-source/release status and submission/publication status

Do not create a separate `talking_points` section by default. Do not put interview notes, presentation logic, "how to explain this project", or other speaker-facing guidance in the public page body. If those notes are useful, keep them in the private `local/*.md` draft instead.

Use public metrics in prose or small summary blocks when tables would be too dense for a webpage. Avoid screenshotting full paper tables unless the table is the central artifact and remains readable on mobile.

## Figures And Assets

For paper-based projects, inspect the PDF and choose figures by page value:

- overview diagrams work well in the method section
- efficiency or quality comparison figures work well in the evaluation section
- sensitivity or ablation figures are optional and should support a specific point
- visual examples are useful near the end when they help non-specialist readers

Store project images under:

```text
assets/img/projects/<project>/
```

Insert figures with repository-local paths:

```html
<figure class="paper-figure paper-figure-wide">
  <img src="/assets/img/projects/<project>/fig3.jpg" alt="Concise accessible description">
  <figcaption>Figure 3. Brief caption explaining why this figure matters.</figcaption>
</figure>
```

Use concise `alt` text that describes the image content, not just the file name.

## Layout And Styling

Before editing CSS, check the existing project layout and styles:

- `_layouts/project.html`
- `assets/css/style.css`
- nearby files in `_projects/`

If a project has no cover image, prefer a centered single-column page:

- centered title area
- readable summary and metadata
- centered prose
- figure widths chosen by content density

Known useful classes in this repository include:

- `.project-hero-plain`
- `.project-summary`
- `.project-brief`
- `.prose`
- `.paper-figure`
- `.paper-figure-wide`
- `.paper-figure-full`

Keep style edits scoped to project pages and reuse existing classes before adding new ones.

## Validation

After content or style changes, run:

```bash
scripts/build.sh
```

Check:

- `_site/projects/<project>/index.html` is generated
- project images are copied into `_site/assets/img/projects/<project>/`
- `local/` content is not published
- no draft placeholders or example project text remain
- title-area links such as Paper and Code render correctly
- figures are present and readable

Useful checks:

```bash
find _site -maxdepth 4 -type f
rg -n "<keyword>" _site/projects/<project>/index.html
```

## IPCV Reference Decisions

Use this as an example of applying the workflow, not as a template for every project.

For IPCV:

- public page: `_projects/ipcv.md`
- assets: `assets/img/projects/ipcv/fig3.jpg` and `assets/img/projects/ipcv/fig4.jpg`
- status wording: `ECCV 2026 在投 / 代码开源`
- emphasis: public method explanation rather than detailed personal contribution
- title-area links: Paper and Code
- page shape: no cover image, centered single-column layout
- Figure 3 belongs in the method section
- Figure 4 belongs in the experiment section

Avoid placing full paper tables on the page by default. Prefer prose or compact metrics when the original table is too dense for web reading.
