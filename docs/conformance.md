# Tests and differences

This page says how the library is checked, which tests are left out, and where it differs from other engines.

## The official tests

The [Technology Compatibility Kit](https://github.com/dmn-tck/tck) (TCK) is the official test suite of DMN. This repository has a copy of its tests at the commit `83608b156ec261462f55d9826ea11bc44f3d9c7d`, in the folder [`tck`](../tck/README.md).

`DMNKitTest` makes one SUnit test of each case when it runs. No test is written by hand.

| Part of the kit | Cases | Passed |
| --- | --- | --- |
| Level 2 | 116 | 116 |
| Level 3 | 3323 | 3313 |
| `non-compliant` | 42 | 42 |

The folder `non-compliant` holds cases that the authors of the kit set aside. They count for no report.

As the runners in the kit do, `DMNKitTest` accepts two numbers that differ by less than 0.00000001.

### The cases that are left out

All 10 are in the file `0076-feel-external-java-test-01`: `boxed_001`, `literal_001`, `literal_002`, `literal_005`, `literal_006`, `literal_007`, `literal_010`, `literal_011`, `literal_012` and `varargs_001`.

They call methods of Java, such as `java.lang.Math.cos`. A model may name any method. So this library reads such a function, and never runs it. The other cases of this file want `null`, and pass.

`DMNKit>>exceptions` holds this list. A test fails when a case of the list passes, so the list cannot grow old.

### Beside other engines

The [README](../README.md#official-tests) has the table. `DMNKitComparison` makes it from the folder `TestResults` of the kit:

```st
comparison := DMNKitComparison in: '/path/to/tck/TestResults' asFileReference.
comparison table.
comparison casesThatMostFail
```

- Passed is the status `SUCCESS`. Not passed is any other status.
- Engines that send no list of cases are not in the table: Fujitsu, OpenRules and Oracle.
- The cases that this library does not pass are passed by five engines: Trisotech, IBM, jDMN, Drools and DecisionToolkit. Four do not pass them: QuantumBPM, openwerk and both of Camunda.
- No case is failed by more than half of the engines.

`DMNKit>>writeResultsTo:` writes our results in the format of the kit.

## A second engine

[Apache KIE](https://kie.apache.org) 10.2.0, the engine of Drools, got the same 5,000 random expressions of FEEL as this library. Both gave a value for every part of each expression, and the values were compared. The seed is fixed, so the expressions are the same each time.

Each difference has a reason in the text of the standard. A difference without one makes the test fail. [The reasons](second-engine.md) lists them.

A reason alone is not enough, because it could hide a fault of this library. `DMNJudgeStandard` computes the value a second time from the tables of the standard, without the operators and functions of the library. Only when it finds the same value may a reason explain the difference. It knows more than half of the expressions, and is checked on them without Java too.

## Faults in tables

1,000 random tables are analysed, with numbers, strings, dates, times, durations and booleans. Then every combination of a small set of values is tried on each. The [faults](faults.md) must be the same: none missing, and none too much.

## Damaged texts

1,000 models and 1,000 expressions are damaged, with a fixed seed. Each must give a value or a clear error. [Models of strangers](safety.md) says more.

## Faults in the library

Tests can be too kind. `DMNPlantedFaultTest` puts a fault into the library for a moment, and the official tests must find it:

- a hit policy that takes the wrong rule;
- an open end of a range that is read as closed;
- a name with a space that is cut in two.

The comparison with the second engine must find faults too. Each function of FEEL in turn gives `null`, and some give an empty list. Durations are compared in whole seconds only. As soon as this changes a value, a difference without a reason must appear. The random expressions never call a few functions, such as `now` and `exp`. The official tests are there for those.

## Run the tests

Load the group `Tests` from a clone, because the tests read files of the repository:

```st
Metacello new
	baseline: 'DMN';
	repository: 'tonel:///path/to/pharo-dmn/src';
	load: 'Tests'
```

Then run the package `DMN-Tests`. The comparison with Apache KIE needs Java 17 and Maven, and is skipped without them. To run it:

```sh
judge/run.sh prepare
export DMN_JUDGE="$PWD/judge/run.sh"
```

Then start the image from this shell, and run `DMNJudgeTest`.

`scripts/update-kit.sh` copies the official tests again. To move to a newer version, change the commit in this script.
