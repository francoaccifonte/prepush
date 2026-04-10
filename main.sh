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
source /Users/francoaccifonte/hcp/prepush/scripts/packwerk.sh

function prepush() {
  local result=0
  prepush_rspec || result=1
  prepush_rubocop || result=1
  prepush_eslint || result=1
  prepush_jest || result=1
  prepush_packwerk || result=1
  return $result
}

function safepush() {
  prepush
  if [ $? -eq 0 ]; then
    if [ -n "$(git status --porcelain)" ]; then
      echo "There are uncommitted or unstaged changes. Please commit them before pushing."
      return 1
    else
      git push -o merge_request.create
    fi
  else
    echo "Prepush checks failed. Not pushing."
    return 1
  fi
}
