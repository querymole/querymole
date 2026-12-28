#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# macOS counterpart of tests/ci.sh without containers (ADR-0066): builds the backend and the FPCUnit tests and runs them
# against one throw-away MySQL server from Homebrew. The server matrix stays on Linux.
#
#   tests/ci-macos.sh [--no-build]
#
# Needs what tools/macos-setup.sh checks and the server: brew install mysql@8.4 (keg-only, no service is started; an
# installed server and its data are not touched). QBR_TEST_PORT names another port than 24003. The SSH tunnel tests
# need the server of tests/ci/sshd and are reported as ignored. Used by the macos job of .github/workflows/test.yml.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
build=1
case "${1:-}" in
  --no-build) build=0 ;;
  "") ;;
  -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
  *) echo "unknown option: $1 (see --help)" >&2; exit 2 ;;
esac
[ "$(uname -s)" = Darwin ] || { echo "this script is for macOS (Linux: tests/ci.sh)" >&2; exit 1; }

BREW="${HOMEBREW_PREFIX:-/opt/homebrew}"
BACKEND_BUILD="$ROOT/backend/build-macos"
MYSQL="$BREW/opt/mysql@8.4"
[ -x "$MYSQL/bin/mysqld" ] || { echo "no server: brew install mysql@8.4" >&2; exit 1; }

if [ "$build" = 1 ]; then
  echo "== build (backend, tests)"
  # keg-only formulae are not on pkg-config's default path (as in build.sh)
  for f in libxml2 pcre mariadb-connector-c; do
    PKG_CONFIG_PATH="$BREW/opt/$f/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
  done
  export PKG_CONFIG_PATH
  cmake -S backend -B "$BACKEND_BUILD" -G Ninja
  cmake --build "$BACKEND_BUILD"
  units="$(ls -d /usr/local/lib/fpc/*/units/aarch64-darwin/fcl-fpcunit | head -1)"
  mkdir -p tests/lib tests/bin
  rm -f tests/bin/qbr_tests
  fpc -Fubindings -Fuapp/compat -Fuapp/src "-Fl$BACKEND_BUILD" "-Fl$BREW/lib" -k-rpath "-k$BACKEND_BUILD" \
    -FUtests/lib -FEtests/bin "-Fu$units" tests/qbr_tests.lpr
fi

echo "== server"
PORT="${QBR_TEST_PORT:-24003}"
export QBR_TEST_PORT="$PORT" QBR_TEST_HOST=127.0.0.1 QBR_TEST_USER=root QBR_TEST_PASSWORD=qbr-test
# a short path: a socket's name may have 103 characters on macOS
DATA="$(mktemp -d /tmp/qbr-mysql.XXXXXX)"
server=""
cleanup() {
  if [ -n "$server" ]; then kill "$server" 2>/dev/null || true; wait "$server" 2>/dev/null || true; fi
  rm -rf "$DATA"
}
trap cleanup EXIT
# --no-defaults: not the settings of an installed server
"$MYSQL/bin/mysqld" --no-defaults --initialize-insecure --datadir="$DATA/data" --log-error="$DATA/init.log" \
  || { cat "$DATA/init.log" >&2; exit 1; }
"$MYSQL/bin/mysqld" --no-defaults --datadir="$DATA/data" --bind-address=127.0.0.1 --port="$PORT" \
  --socket="$DATA/s" --pid-file="$DATA/pid" --mysqlx=OFF --log-error="$DATA/server.log" &
server=$!
admin() { "$MYSQL/bin/mysql" --no-defaults --socket="$DATA/s" -uroot "$@"; }
for _ in $(seq 60); do
  if admin -e 'SELECT 1' >/dev/null 2>&1; then break; fi
  kill -0 "$server" 2>/dev/null || break
  sleep 1
done
# root from everywhere with the test password, as in the server containers of the matrix
admin -e "CREATE USER 'root'@'%' IDENTIFIED BY 'qbr-test'; GRANT ALL ON *.* TO 'root'@'%' WITH GRANT OPTION;
  ALTER USER 'root'@'localhost' IDENTIFIED BY 'qbr-test'" || { tail -20 "$DATA/server.log" >&2; exit 1; }

echo "== tests"
# macOS has no timeout command
/usr/bin/perl -e 'alarm 300; exec @ARGV' tests/bin/qbr_tests --all --format=plain | tee "$DATA/tests.log"
grep -qE 'Number of run tests: +[1-9]' "$DATA/tests.log"
grep -qE 'Number of errors: +0' "$DATA/tests.log"
grep -qE 'Number of failures: +0' "$DATA/tests.log"
