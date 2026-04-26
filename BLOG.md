---
title: "Prism Split - Optics Puzzles With A Single Drag"
date: 2026-04-26
categories:
  - Games
  - Mobile
tags:
  - flutter
  - puzzle
  - optics
  - hyper-casual
  - android
excerpt: "White light enters the prism. Five colors come out. Aim the right one at the target crystal. The whole game is one drag."
featured_image: /assets/games/prism-split-feature.png
---

## A Physics Class You Actually Liked

**Prism Split** turns the dispersion diagram from grade-school science into a rapid-fire puzzle. A white beam enters a triangular prism. Five colored rays exit in a fan - red, orange, yellow, green, blue. Somewhere on screen sits a crystal lit in one of those colors. Your job is to rotate the prism so the matching ray lands on the crystal.

That is it. There is no time pressure, no enemies, no menus. Just rotation and aim. The game lives or dies on its tactile feel.

## Why It Works

Hyper-casual puzzles need an instant feedback loop. Prism Split delivers visual confirmation the moment you cross the matching angle - the crystal pulses, the score ticks, the next puzzle appears. There is no gap between attempt and reward.

The hidden hook is **angular calibration**. Your fingers learn to translate horizontal drag distance into rotation amount. Within five rounds you stop overshooting. Within ten you start anticipating where the next crystal will be. The skill curve is invisible but undeniable.

## Built In Flutter

A single `CustomPainter` draws the white beam, prism, five emergent rays, and the crystal. The whole rendering is under fifty lines. Hit detection is a dot product between the target color's ray direction and the vector to the crystal. Within a small angular tolerance and the round resets.

No level data, no asset packs, no shaders. Just trigonometry.

## Try It

Source, custom icon, sound effect, release APK on GitHub. Sideload, set a score, then realize you can do it without thinking.
