# FEEL, the expression language

FEEL is the language of the cells and expressions in DMN. You can use it without a model.

```smalltalk
FEEL evaluate: '1 + 2 * 3'. "7"
FEEL evaluate: 'if Age >= 18 then "adult" else "minor"' with: { 'Age' -> 20 }. "'adult'"
FEEL does: 7 match: '[1..5], > 6'. "true"
```

`does:match:` runs a test, as in a cell on the left of a table. A comma means "or".

## What the language has

- **Numbers** with 34 decimal digits: `0.1 + 0.2` is exactly `0.3`.
- **Strings**, with functions such as `upper case`, `substring`, `split`, `matches` and `replace`.
- **Dates and times**: `date("2026-12-25")`, `time("10:30:00")`, `duration("P1DT2H")` and `duration("P1Y2M")`. `@"2026-12-25"` is a short form.
- **Lists**: `[1, 2, 3]`. The first element is `list[1]`, the last is `list[-1]`, and `list[item > 1]` filters.
- **Contexts**, which are values with names: `{name: "Ada", age: 36}.age`.
- **Ranges**: `[1..5]`, `(1..5)`, `> 5`.
- **Loops and questions**: `for x in list return x * 2`, `some x in list satisfies x > 2`, `every …`.
- **Functions**: about a hundred of the standard, and `function(a, b) a + b`.

```smalltalk
FEEL evaluate: 'for x in [1, 2, 3] return x * 2'. "an Array(2 4 6)"
FEEL evaluate: '[{name: "Ada", age: 36}, {name: "Bob", age: 17}][age >= 18].name[1]'. "'Ada'"
(FEEL evaluate: 'date("2026-01-31") + duration("P1M")') printString. "'2026-02-28'"
```

The [standard](https://www.omg.org/spec/DMN/) describes the language in its chapter 10.

## Names with spaces

A name in FEEL can hold spaces, and even signs such as `-` or `+`. The names that are known decide how the text is read:

```smalltalk
FEEL evaluate: 'Monthly Salary * 12' with: { 'Monthly Salary' -> 2500 }. "30000"
FEEL evaluate: 'a-b' with: { 'a' -> 5. 'b' -> 3 }. "2"
FEEL evaluate: 'a-b' with: { 'a' -> 5. 'b' -> 3. 'a-b' -> 100 }. "100"
```

So an expression must know its names before it is read. A dictionary of values gives them.

## Null has a reason

An error in the text signals a `FEELSyntaxError`:

```smalltalk
FEEL evaluate: '1 +'.
"FEELSyntaxError: The expression ends too early, at character 4 of 1 +"
```

An error during the run does not stop it. The part that went wrong gives `null`, as the standard says. `FEELExpression` keeps the reason:

```smalltalk
expression := FEEL expression: 'price * 1.2'.
expression at: 'price' put: 'ten'.
expression value. "nil"
expression problems first printString. "'I cannot multiply with ""ten"" and 1.2, in price * 1.2'"
```

`null` is a value too, so a `nil` without a problem is an answer: `null = null` is `true`.

True and false have a third partner in `null`: `false and null` is `false`, but `true and null` is `null`.

## Time zones

`time("10:00:00@Europe/Paris")` needs the rules of the zone. The library reads them from the operating system, on Linux and macOS. Windows has no such files. There, use offsets such as `+01:00`.
