function get_modified_files() {
  local default_main_name="main"
  local main_branch=$(git rev-parse --abbrev-ref origin/HEAD 2>/dev/null | sed 's|^origin/||')
  main_branch=${main_branch:-$default_main_name}
  local merge_base=$(git merge-base "$main_branch" HEAD)
  git diff --name-status "$merge_base" -- $@ | awk '$1 != "D" { if ($1 ~ /^R/) print $3; else print $2 }'
}

source /Users/francoaccifonte/hcp/prepush/scripts/rubocop.sh
source /Users/francoaccifonte/hcp/prepush/scripts/rspec.sh
source /Users/francoaccifonte/hcp/prepush/scripts/eslint.sh
source /Users/francoaccifonte/hcp/prepush/scripts/jest.sh

function prepush() {
  prepush_rspec
  prepush_rubocop
  prepush_eslint
  prepush_jest
}

function safepush() {
  prepush
  if [ $? -eq 0 ]; then
    if [ -n "$(git status --porcelain)" ]; then
      echo "There are uncommitted or unstaged changes. Please commit them before pushing."
      return 1
    else
      git push
    fi
  else
    echo "Prepush checks failed. Not pushing."
    return 1
  fi
}
