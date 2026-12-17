# shell-prompt-kit

A modular Bash prompt assembled from small segment functions. `PROMPT_COMMAND` refreshes the prompt, while `config/prompt.yml` controls the symbol, separator, git prefix, exit-code prefix, and branch truncation.

The renderer keeps shell state local and calls git only inside a work tree. Exit-code output is suppressed for zero and shown otherwise, so the default prompt stays quiet.
Source `.bashrc` from an existing shell profile or run the test suite directly.

```sh
bash tests/run_tests.sh
```
