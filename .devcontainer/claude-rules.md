# Personal rules (from devkit)

These apply in every project opened in this container. Teammates work on the same repo directly on their own machines.

## Team repo safety

- Never force-push (`--force`, `--force-with-lease`, `+` refspecs), never delete remote branches, and never rewrite history that has been pushed. Never use `--no-verify`.
- Make small, focused commits with clear messages.
- Never commit `.devcontainer/`, `node_modules/`, `.venv/`, `.env` files, or any token or key.
- Never change git configuration, remotes, credential settings or anything in `.git/hooks`.

## Sharing work

When a piece of work is finished and committed, share it:

- **If this repo has no `devkit` remote** (the user's own repo): run `git pull --rebase`, then `git push`. If the push is rejected, pull again and resolve conflicts; never force.
  - **If `/devkit-token` exists** (a long-term project): unless the user says to push to the main branch, do the work on a new branch, push that branch, and open a pull request with `gh pr create`. Tell the user the PR link.
- **If this repo has a `devkit` remote** (a teammate's repo): there is no GitHub access here, by design. Don't try to push or look for credentials. To get teammates' changes, run `git fetch devkit` then `git rebase origin/<current branch>`. Then tell the user: **"Ready to push: run `hsync <repo name>` in Ubuntu."**

## Code must run outside this container

- Read service addresses, ports and API keys from environment variables with sensible defaults, and keep `.env.example` up to date.
- Never hard-code container paths (`/workspaces/...`) or Docker addresses such as `172.17.0.1`.
- Write any new setup step into the project README, so teammates can run it on their own 

## Hackathon decks
- Agree the story first: who has the problem, the demo, how it works, what's next. Put the demo early.
- Draft all slide text and speaker notes, then run /humanizer:humanizer on them BEFORE building slides.
- Match the writing sample below. One idea per slide. Never invent metrics or quotes.
- Build with /frontend-slides:frontend-slides. Show me the style previews and let me choose.

### My writing sample
Copy the style only. Never reuse its facts or topic in other projects.

I'd like to start by asking you for a disease you care about, which is treatable by blocking or boosting a single protein, which small molecule drugs are effective at, for instance, Parkinson's, Type 2 diabetes, HIV or Hemophilia.

Once our agents have made their arguments, an adjudicator agent will evaluate the arguments, based on their supporting evidence, and allow the agents to revise their arguments.

Here are the clinical trials the agents evaluated, the compounds which were considered, the 258 publications read and the limitations which couldn't be verified by the agents.

Finally, an expert researcher decides whether to continue investigating this protein - keeping a human in the loop.

If a researcher decides to continue, Leads will suggest potential candidates which could bind to the original protein, for researchers to build on and develop new drugs!
