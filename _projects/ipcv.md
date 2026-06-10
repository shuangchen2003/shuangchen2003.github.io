---
title: "IPCV：视觉编码器信息保持压缩"
subtitle: "训练无关的视觉 token 压缩框架，降低 MLLM 图像与视频推理成本"
period: "2025.07 - 2025.12"
role: "方法设计与实验分析"
status: "ECCV 2026 在投 / 代码开源"
sort_order: 1
tags:
  - "MLLM"
  - "VLM 推理加速"
  - "Visual Token Compression"
  - "Training-free"
summary: "IPCV 针对多模态大模型中视觉编码器计算开销高、LLM 侧压缩无法覆盖 ViT 成本的问题，提出一种训练无关的信息保持压缩框架。方法在 ViT 浅层剪除冗余视觉 token，同时通过邻居引导重建与注意力稳定机制降低信息损失，在图像与视频理解任务上取得更好的速度-性能权衡。"
problem: "高分辨率图像、多图与视频输入会产生大量视觉 token，使 ViT 编码与 LLM prefill 都成为多模态推理瓶颈；只在 LLM 侧压缩难以降低视觉编码器成本，而直接在 ViT 内剪枝又可能移除对文本推理关键的视觉线索。"
approach: "IPCV 将压缩位置前移到视觉编码器内部，通过浅层 token pruning 降低 ViT 后续计算；随后用 Neighbor-Guided Reconstruction 近似恢复被剪 token 的语义演化，并用 Attention Stabilization 稳定保留 token 的中间层表示。"
impact: "论文在 Qwen2-VL 与 InternVL3 等模型上验证了 IPCV 的泛化性，并在多种图像、视频理解基准上优于多种 training-free token compression baseline；当前工作处于 ECCV 2026 在投阶段，代码已开源。"
links:
  - label: "Paper"
    url: "https://arxiv.org/abs/2512.18747"
  - label: "Code"
    url: "https://github.com/Perkzi/IPCV"
---

## 背景

多模态大模型在图像、视频和文档理解任务上通常需要处理大量视觉 token。随着输入分辨率、帧数和多图场景复杂度提升，视觉编码器本身的计算成本不再可以忽略；如果只在 LLM 阶段压缩 token，ViT 侧延迟仍会成为端到端推理的瓶颈。

相比之下，直接在视觉编码器内部剪枝可以更早降低计算量，但它也更危险：ViT 阶段尚未与语言进行充分交互，被剪掉的 token 可能恰好包含后续文本推理所需的细粒度线索；同时，ViT 的双向注意力会让删除 token 带来的特征扰动传播到保留 token 中。

## 方法

IPCV 的核心目标是在不重新训练模型的前提下，将视觉编码器中的冗余 token 尽早压缩，同时尽量保持传递给 LLM 的视觉信息完整性。方案围绕两个关键问题展开：一是被剪 token 的语义信息如何补偿，二是 ViT 中保留 token 的表示如何在剪枝后保持稳定。

<figure class="paper-figure paper-figure-wide">
  <img src="/assets/img/projects/ipcv/fig3.jpg" alt="IPCV 方法总览：ViT 侧剪枝、Neighbor-Guided Reconstruction 和 Attention Stabilization">
  <figcaption>Figure 3. IPCV 方法总览：在视觉编码器浅层剪除冗余 token，通过 NGR 恢复被剪 token，并用 AS 稳定中间层注意力。</figcaption>
</figure>

- **ViT-side token pruning**：在视觉编码器浅层识别并移除冗余视觉 token，从源头减少后续 ViT block 的计算量。
- **Neighbor-Guided Reconstruction**：利用被剪 token 与相似保留 token 的特征演化相似性，在后续层中近似恢复被剪 token 的表示，降低语义信息损失。
- **Attention Stabilization**：让被剪 token 以近似的 key/value 形式继续参与若干中间层注意力，减少剪枝对保留 token 表示的扰动。
- **Final reintegration**：在传入 LLM 前恢复完整视觉 token 序列，使方法保持接口兼容，并能与 LLM 侧压缩方法组合使用。

## 实验

论文在 Qwen2-VL-7B-Instruct 和 InternVL3-38B 等模型上进行验证，覆盖图像理解与视频理解任务。实验比较了 ViT 侧压缩方法、LLM 侧压缩方法，以及二者组合后的端到端速度-性能权衡。

<figure class="paper-figure paper-figure-full">
  <img src="/assets/img/projects/ipcv/fig4.jpg" alt="IPCV 与 ViT/LLM token 压缩 baseline 的准确率和相对延迟对比">
  <figcaption>Figure 4. IPCV 与 ViT/LLM baseline 的效率对比：在 MMBench 和 VizWiz 上展示 accuracy 与 relative latency 的权衡。</figcaption>
</figure>

在 Qwen2-VL 图像任务中，IPCV 在约 70.9% 的相对延迟下保留了 97.8% 的平均性能；进一步提高压缩强度时，也能在明显低于原始推理成本的情况下保持较高准确率。在视频任务中，IPCV 同样表现出更稳定的速度-性能折中，说明视觉侧信息保持压缩对于长序列视觉输入尤其关键。

## 开源与状态

当前工作处于 ECCV 2026 在投阶段，论文以 arXiv 形式公开，代码仓库已开源。公开材料包含方法说明、实验结果与复现实验所需的实现入口，可用于验证视觉编码器侧 token 压缩在图像和视频理解任务上的速度-性能权衡。
