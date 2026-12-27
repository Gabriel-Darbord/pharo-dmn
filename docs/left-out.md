# What is left out

## Not part of this library

- **BPMN and CMMN.** DMN can stand beside them. This library runs decisions only, and no processes.
- **An editor.** Draw your tables in [an editor for DMN](first-table.md). The inspector shows a model, and cannot change it.
- **Writing `.dmn` files.** A model that you write in Pharo stays in Pharo.

## Parts of the standard that do not run

- **Functions in Java and PMML.** They are read, so a model with such a function loads. A call gives `null` with a reason. Give your program's version of it [as a function of your own](functions.md).
- **Imports of other kinds**, such as XML Schema. Only an import of another DMN model counts.
- **Imports from the network.** Give the other models as texts with `fromString:imports:`, or put them in the same folder.

## Read, but not used

The library reads the diagram, the extensions of a vendor, authority requirements, knowledge sources, business context and performance indicators as part of a right file, and does nothing with them.

## Versions

Models of DMN 1.2 to 1.5 load. DMN 1.1 does not.

## Choices where engines differ

- When no rule of a table holds and there is no default, the result is `null` with a problem. This is so for every hit policy.
- A value that an input or output column does not allow is taken as `null`, with a problem. So a default or a cell with `-` still applies to such an input.
- A function that calls itself without end is an error, `FEELLimitExceeded`, and not `null`.
- A context keeps its entries in the order of the text.
- Names of time zones need the files of the operating system. [Windows has none](feel.md#time-zones).
