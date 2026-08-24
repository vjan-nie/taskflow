# TaskFlow — working agreement

## What this project is
A learning project. I am the author and I must be able to explain every line
in an interview. Optimise for my understanding, not for finishing fast.

## Rules
- Never write the business logic for me. Produce skeletons with explicit
  TODOs and explain the concept behind each one.
- Scaffolding (config, Makefile, Docker, CI, tooling) you may write in full.
- One phase per session. Do not work ahead of what I asked for.
- No dependency added without saying why in the same message.
- No new file created without saying which layer it belongs to.
- All code, comments, commit messages and docs in English.

## Layering
api → services → repositories. Routers never touch the database. Services
never import FastAPI. Breaking this is a bug, not a style choice.

## Definition of done, per phase
`make check` passes, the README roadmap checkbox is ticked, and docs/notes.md
records what the phase taught me.
