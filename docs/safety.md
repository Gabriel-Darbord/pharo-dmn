# Models of strangers

You can run a model that you did not write. This page says what it can do, and what it cannot.

## A model runs no code of the image

- An expression in FEEL reaches only its names and the functions of the standard, and [those that you add](functions.md). It cannot send a message to an object.
- A model can define a function in Java or PMML. The library reads such a function, and never runs it. A call gives `null` with a reason.
- Only values of FEEL go into a model. Another object is refused, so a model never holds one of yours.

## A model reads no other files

- `DMNModel class>>fromString:` reads only the text.
- `DMNModel class>>fromFile:` reads the file. If the model imports others, it looks for them among the `.dmn` files of the same folder. It never leaves this folder, and never uses the network. An address in the model is not followed.
- A text with a document type is refused. This stops XML that grows without end, and XML that reads files.

## A model that never ends is stopped

A run counts its steps, and how deep its functions call each other. When it goes over a limit, it signals a `FEELLimitExceeded`. Every run has limits, and you can set your own:

```smalltalk
expression := FEEL expression: 'count(for i in 1..1000000000 return i)'.
expression limits: (FEELLimits new steps: 10000; depth: 100; yourself).
expression value.
"FEELLimitExceeded: The run took more than 10000 steps"
```

```smalltalk
model := DMNModel named: 'Endless'.
(model addDecision: 'Loop' type: 'number') expression: '{f: function(n) f(n + 1), r: f(1)}.r'.
run := model newRun.
run limits: (FEELLimits new steps: 1000; yourself).
[ run valueOf: 'Loop'. false ] on: FEELLimitExceeded do: [ :error | true ]. "true"
```

- Long lists and strings count too, before they are made. So a run also stops before it fills the memory.
- A list can hold the same list many times, so a short text can stand for a list without end. Each part counts each time that the run compares it, looks into it or prints it.
- The values that you give to a run count too, because they may come from another model. Set the limits before you give the values.
- A number with a huge exponent, such as `1e999999999`, is no trouble. A function that needs a small number gives `null` for it.
- A regular expression counts each trial. A bad pattern stops at the limit too.
- The limit is a number of steps and not a time, so that the same model stops at the same place on every machine.
- `FEELLimitExceeded` does not become `null`. It reaches your program.

## What the limits do not cover

- Reading the text. The time grows with the length of the text, so refuse texts that are too long for you.
- The blocks of your own functions.
- The search for [faults in a table](faults.md), which has its own limit.

## How it was checked

The tests damage 1,000 models and 1,000 expressions in many ways, always the same with the same seed: they cut texts, exchange parts, repeat elements and put in strange characters. Each must give a value or a clear error: no other error, no endless loop and no full memory.
