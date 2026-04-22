# Android Incoming Call Integration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Android 10+ で着信イベントを取得し、Flutterの照合/通知処理へ橋渡しする。

**Architecture:** Android `CallScreeningService` で番号取得し、`EventChannel` 経由でFlutterに配信する。Flutterは `IncomingCallUseCase` で既存の正規化・照合・通知に接続する。

**Tech Stack:** Flutter, Kotlin, EventChannel, Android CallScreeningService

---

### Task A: Android call screening bridge
- Add service/receiver/manifest wiring for incoming-call relay.

### Task B: Flutter event/use-case integration
- Add EventChannel wrapper + use-case + customer directory abstraction.

### Task C: Tests and verification
- Add use-case tests and run project verification subset.
