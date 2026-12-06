# my-notes

Sometimes I push my notes to https://morzsk.github.io/my-notes/

Powered by https://github.com/jackyzha0/quartz

```sh
git clone git@github.com:morzsk/my-vault.git ../my-notes  # first time
nix develop
git -C ../my-notes pull --ff-only                         # update notes
scripts/build-quartz.sh --serve                           # preview
scripts/build-quartz.sh                                   # build to docs/
```
