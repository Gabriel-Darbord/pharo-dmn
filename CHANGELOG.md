# Changelog

## Unreleased

### Added

- **FEEL**, the expression language of DMN: numbers with 34 decimal digits, dates, times and durations, lists, contexts, ranges, functions, names with spaces, and the functions of the standard. An error gives `null`, and the reason can be read.
- **Models**: `DMNModel` reads the XML of DMN 1.2 to 1.5, with its imports. A wrong model gives an error that names the element.
- **Runs**: decisions, decision tables with every hit policy, business knowledge models, decision services and all boxed expressions. The official tests of the levels 2 and 3 pass, except those that call Java.
- **Tables and models written in Pharo**, and functions of the program as blocks.
- **Explanations**: a run says which rules matched, which cells did not, and why a value is `null`.
- **Faults of a table**: gaps and overlaps, found before the table runs.
- **Limits**: a run that takes too many steps or too much memory stops.
- **Panes for the inspector**: the graph of a model with the values of a run, the rules of a table, the problems and the faults.
