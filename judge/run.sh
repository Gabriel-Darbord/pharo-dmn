#!/bin/sh
# Evaluates the expressions of a file with Apache KIE: run.sh <expressions> <values>.
# "run.sh prepare" compiles it before, and needs Java 17 and Maven.
set -e
here=$(cd "$(dirname "$0")" && pwd)
if [ "$1" = prepare ]; then
    shift
    exec mvn -q -B -f "$here/pom.xml" "$@" package dependency:build-classpath -Dmdep.outputFile=target/classpath
fi
exec java -cp "$here/target/classes:$(cat "$here/target/classpath")" Judge "$@"
