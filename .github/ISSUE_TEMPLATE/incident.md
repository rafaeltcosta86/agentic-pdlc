---
name: Incident
about: Something broke in production; the issue goes back into the PDLC cycle
title: 'incident: '
labels: type:incident
assignees: ''
---

## Severity

<!-- Pick one. Grave: production down, wrong data, or security. Not grave: anything else. -->
- [ ] Grave — fix now with a minimal `hotfix/<N>-<slug>` branch, then open a new issue for the root cause
- [ ] Not grave — this issue follows the full cycle from Gate 1

## What happened

<!-- When it started, what users saw, how it was detected. -->

## Impact

<!-- Who and how many were affected; data or money involved. -->

## Diagnosis

<!-- agent fills: likely cause, evidence (logs, commits), what changed recently. -->

## Problem

<!-- The intent: the problem to solve, in one to three sentences. -->

## Solution

<!-- agent fills during detailing — options, then the chosen one -->
