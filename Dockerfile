FROM alpine:3.21

RUN apk add --no-cache lua5.1

WORKDIR /workspace

COPY CombatTracker ./CombatTracker
COPY tests ./tests

CMD ["sh", "-c", "set -eu; find CombatTracker tests -name '*.lua' -print0 | xargs -0 -n1 luac5.1 -p; lua5.1 tests/run.lua"]
