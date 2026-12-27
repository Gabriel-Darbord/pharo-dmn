# Your own functions

A model can define functions in FEEL, as a business knowledge model. When FEEL is not enough, your program can give a function that runs a block of Pharo.

```smalltalk
words := FEELFunction
	named: 'word count'
	parameters: #( 'text' )
	types: { FEELType string }
	do: [ :text | text substrings size ].

model := DMNModel named: 'Library'.
model addFunction: words.
model addInput: 'Title' type: 'string'.
(model addDecision: 'Is Long' type: 'boolean')
	requires: 'Title';
	expression: 'word count(Title) > 3'.
model evaluate: 'Is Long' with: { 'Title' -> 'The Art of Computer Programming' }. "true"
```

All expressions of the model can call it. The model needs no arrow for it. Add it after you read a model from a file, and before you run it.

For one expression, give the function like a value:

```smalltalk
expression := FEEL expression: 'word count("one two")'.
expression at: 'word count' put: words.
expression value. "2"
```

## Arguments and results

- An argument is a value of FEEL: a `Decimal`, a string, an `Array` for a list, an `OrderedDictionary` for a context.
- An argument that does not have the type of its parameter gives `null`, and the block does not run. `named:parameters:do:` takes values of every type.
- The result can be any object with a value in FEEL. [Tables and models in Pharo](in-pharo.md#values) lists them.

## Errors

To give `null` with a reason, signal a `FEELFailure`:

```smalltalk
rate := FEELFunction named: 'rate' parameters: #( 'currency' ) do: [ :currency |
	currency = 'EUR' ifTrue: [ 1 ] ifFalse: [ FEELFailure signal: 'I have no rate for ' , currency ] ].
expression := FEEL expression: 'rate("XYZ") * 10'.
expression at: 'rate' put: rate.
expression value. "nil"
expression problems first text. "'I have no rate for XYZ'"
```

A division by zero, or another arithmetic error, gives `null` too. Every other error of the block goes to your program, because it is a bug.

## Think about who writes the model

A model can call every function that you add, with every argument. Do not add a function that a stranger should not call. [Models of strangers](safety.md) says what the library does for you. The limits count the work of FEEL, and not the work inside your block.
