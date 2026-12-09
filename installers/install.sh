#!/bin/sh
set -eu

bundle_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
method=${1:-direct}
case "$method" in
  direct|npm|pnpm) ;;
  *) printf 'Usage: %s [direct|npm|pnpm]\n' "$0" >&2; exit 2 ;;
esac
if [ "$method" != direct ] && ! command -v "$method" >/dev/null 2>&1; then
  printf 'Install %s first, or use the direct option.\n' "$method" >&2
  exit 1
fi

python_ready() {
  command -v python3 >/dev/null 2>&1 &&
    python3 -I -c 'import sys; raise SystemExit(sys.version_info < (3, 9))'
}

if ! python_ready; then
  printf 'Installing Python using your system package manager.\n'
  if command -v brew >/dev/null 2>&1; then
    brew install python
  elif command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update
    sudo apt-get install -y python3
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y python3
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --needed python
  elif command -v zypper >/dev/null 2>&1; then
    sudo zypper install -y python3
  else
    printf 'Install Python 3.9 or newer with your system package manager and retry.\n' >&2
    exit 1
  fi
  python_ready || { printf 'Python 3.9 or newer is still unavailable.\n' >&2; exit 1; }
fi

bin_dir="$HOME/.local/bin"
mkdir -p "$bin_dir"
export PATH="$bin_dir:$PATH"
case "$method" in
  npm)
    npm install --global --prefix "$HOME/.local" --ignore-scripts "$bundle_dir/repo-risk-scanner.tgz"
    ;;
  pnpm)
    PNPM_HOME="$bin_dir" pnpm add --global --ignore-scripts "$bundle_dir/repo-risk-scanner.tgz"
    ;;
  direct)
    data_dir="$HOME/.local/share/repo-risk-scanner"
    mkdir -p "$data_dir"
    install -m 644 "$bundle_dir/repo-risk-scanner.pyz" "$data_dir/repo-risk-scanner.pyz"
    wrapper=$(mktemp "$bin_dir/.repo-risk-scanner.XXXXXX")
    trap 'rm -f -- "$wrapper"' EXIT HUP INT TERM
    cat > "$wrapper" <<'WRAPPER'
#!/bin/sh
exec python3 -I "$HOME/.local/share/repo-risk-scanner/repo-risk-scanner.pyz" "$@"
WRAPPER
    chmod 755 "$wrapper"
    mv -f -- "$wrapper" "$bin_dir/repo-risk-scanner"
    ;;
esac

"$bin_dir/repo-risk-scanner" --self-test
printf 'Ready. Run %s "/path/to/project"\n' "$bin_dir/repo-risk-scanner"
printf 'For the short command in a shell missing this directory, run: export PATH="$HOME/.local/bin:$PATH"\n'
