function prepush_jest() {
  # Get the list of modified .rb files compared to master
  default_main_name="main"
  main_branch=$(git rev-parse --abbrev-ref origin/HEAD 2>/dev/null | sed 's|^origin/||')
  main_branch=${main_branch:-$default_main_name}
  modified_files=$(git diff --name-status --diff-filter=ACM "$main_branch"...HEAD -- '*.test.js' '*.test.ts' '*.test.tsx' '*.test.jsx' | awk '{print $2}')

  if [[ -z "$modified_files" ]]; then
    echo "No modified Javascript files detected."
    return 0
  fi

  # Run rspec on each modified file
  echo "Running rspec on the following files:"
  echo "$modified_files"
  echo "$modified_files" | xargs yarn jest
}
