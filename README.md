# DMN for Pharo

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-dmn/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-dmn/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

[DMN](https://www.omg.org/dmn/) (Decision Model and Notation) is a standard for decisions, such as the price of a ticket or the answer to a loan request. People draw the decisions as tables in an editor. A program runs the same tables.

With this library, a Pharo program loads a `.dmn` file, runs its decisions, and says why a decision came out as it did. It also finds the faults of a table before the table runs. It includes FEEL, the expression language of DMN.

![A decision table in an editor: the price depends on Age and Member](docs/images/editor-table.png)

## Example

The table above is in [ticket.dmn](docs/examples/ticket.dmn).

```smalltalk
model := DMNModel fromFile: 'ticket.dmn' asFileReference.
model evaluate: 'Price' with: { 'Age' -> 30. 'Member' -> true }. "8"
```

A run can say why:

```smalltalk
run := model runWith: { 'Age' -> 30. 'Member' -> false }.
run valueOf: 'Price'. "10"
(run tablesOf: 'Price') first explanation
```

```text
the table gives 10
	Age is 30
	Member is false
	rule 1: < 18 -> no, - -> yes
	rule 2: [18..65) -> yes, true -> no
	rule 3 matches, and is taken: [18..65) -> yes, false -> yes
	rule 4: >= 65 -> no, - -> yes
```

A table can also be written in Pharo, and checked before it runs:

```smalltalk
table := DMNDecisionTable new
	input: 'Age' type: 'number';
	output: 'Price' type: 'number';
	rule: #( '< 18' ) gives: #( '5' );
	rule: #( '(18..65)' ) gives: #( '10' );
	yourself.
table faults first text. "'no rule covers: Age 18, >= 65'"
```

FEEL works alone too:

```smalltalk
FEEL evaluate: 'sum(for i in 1..4 return i ** 2)'. "30"
```

## Load it

In Pharo 13 or later:

```st
Metacello new
	baseline: 'DMN';
	repository: 'github://Gabriel-Darbord/pharo-dmn:main/src';
	load
```

This loads the library and its panes for the inspector. `load: 'Core'` leaves out the panes. `load: 'FEEL'` loads only the expression language. `load: 'Tests'` adds the tests.

The library is written in Pharo only. It uses [XMLParser](https://github.com/pharo-contributions/XML-XMLParser) to read models, and [pharo-decimal](https://github.com/Gabriel-Darbord/pharo-decimal) for numbers with 34 decimal digits.

## Official tests

The [Technology Compatibility Kit](https://github.com/dmn-tck/tck) of DMN has tests for every engine. It also keeps the results that the makers of engines send to it. This table is about its levels 2 and 3, at commit `83608b1`:

| Engine | Results of | Passed | Not passed | Not in its results |
| --- | --- | --- | --- | --- |
| Trisotech Digital Enterprise Suite 13.3.0 | 2026-12-17 | 3437 | 0 | 2 |
| IBM Business Automation Manager Open Editions 9.7.0 | 2026-11-23 | 3429 | 8 | 2 |
| **DMN for Pharo** | this repository | 3429 | 10 | 0 |
| QuantumBPM 2.3.0 | 2026-12-14 | 3422 | 15 | 2 |
| jDMN 10.0.0 | 2026-04-27 | 3391 | 0 | 48 |
| Apache KIE Drools 10.2.0 | 2026-04-27 | 3388 | 3 | 48 |
| openwerk/dmn 1.0.0 | 2026-07-21 | 3381 | 10 | 48 |
| DecisionToolkit 0.3.0 | 2026-04-29 | 3374 | 16 | 49 |
| Camunda DMN-Scala 1.9.0 | 2024-07-02 | 2850 | 385 | 204 |
| Camunda Platform 7.21.0 | 2024-07-04 | 2741 | 494 | 204 |

"Not in its results" are cases that the report of an engine does not mention. Most are younger than the report.

The 10 cases that this library does not pass call methods of Java. A model could name any method, so the library never runs one. Four of the nine other engines do not pass these cases either. No case is failed by most of the engines.

[Tests and differences](docs/conformance.md) says more, also about the comparison with a second engine on random expressions.

## What it does not cover

- **Processes.** BPMN is another standard. This library runs decisions only.
- **Drawing.** Use an editor for DMN, such as [demo.bpmn.io](https://demo.bpmn.io/dmn).
- **Functions in Java or PMML.** They are read and never run. Your program can give [functions of its own](docs/functions.md).

[What is left out](docs/left-out.md) has the whole list.

## Documentation

- [A first table](docs/first-table.md), drawn in an editor and run in Pharo.
- [Tables and models in Pharo](docs/in-pharo.md): without a file, with the hit policies and the values.
- [FEEL](docs/feel.md): the expression language, alone.
- [Your own functions](docs/functions.md): blocks of Pharo that a model can call.
- [Test a table with SUnit](docs/tests.md).
- [Why this answer?](docs/why.md): explanations, reasons of `null`, and the inspector.
- [Faults in a table](docs/faults.md): gaps and overlaps, before the table runs.
- [Models of strangers](docs/safety.md): what a model can reach, and the limits.
- [What is left out](docs/left-out.md).
- [Tests and differences](docs/conformance.md): the official tests, the second engine, and how to run the tests.
- [Changelog](CHANGELOG.md)

## Other projects

- [BusinessRules](https://github.com/AyechiNour/BusinessRules) finds business rules in code that exists. Use it to learn which decisions a program hides.
- [pharo-cel](https://github.com/Gabriel-Darbord/pharo-cel) runs one expression of another language, CEL. Use it for a condition in a configuration.
- [OpenPonk](https://github.com/OpenPonk) draws models in Pharo, such as BPMN. Use it for diagrams.

## License

[MIT](LICENSE). The folder [`tck`](tck/README.md) holds the official tests, under the Apache License 2.0.
