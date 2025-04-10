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
