function prepush_jest() {
  modified_files=$(get_modified_files "*.test.js" "*.test.ts" "*.test.tsx" "*.test.jsx")

  if [[ -z "$modified_files" ]]; then
    echo "No modified Javascript files detected."
    return 0
  fi

  # Run rspec on each modified file
  echo "Running rspec on the following files:"
  echo "$modified_files"
  echo "$modified_files" | xargs yarn jest
}
