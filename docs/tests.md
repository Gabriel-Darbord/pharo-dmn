# Test a table with SUnit

A decision table is part of your program, so it deserves tests. The examples test the table of [the first page](first-table.md).

```
TestCase << #TicketTest
	slots: { #model };
	package: 'Shop-Tests'
```

Read the model before each test, and give the question a name:

```
setUp

	super setUp.
	model := DMNModel fromFile: 'ticket.dmn' asFileReference
```

```
priceAt: anAge member: aBoolean

	^ model evaluate: 'Price' with: {
			  ('Age' -> anAge).
			  ('Member' -> aBoolean) }
```

## Test the values

Test both sides of each border. This is where a table goes wrong most often.

```
testPriceChangesAt18

	self assert: (self priceAt: 17 member: false) equals: 5.
	self assert: (self priceAt: 18 member: false) equals: 10
```

```
testMembersPayLess

	self assert: (self priceAt: 30 member: true) equals: 8
```

## Test the rule

Two rules can give the same value. When the rule matters, ask the table which one it took:

```
testTheThirdRuleGivesTheFullPrice

	| run |
	run := model runWith: {
			       ('Age' -> 30).
			       ('Member' -> false) }.
	run valueOf: 'Price'.
	self assertCollection: (run tablesOf: 'Price') first matchedNumbers asArray equals: #( 3 )
```

## Test that the table has no faults

This one test finds every case that somebody forgot, and every pair of rules that overlap, also after the next change of the table:

```
testTheTableHasNoFault

	self assertEmpty: model problems.
	self assertEmpty: model faults
```

`problems` lists the expressions that cannot be read. `faults` is about the rules, and [Faults in a table](faults.md) says what it can see.

## A clock that stands still

A model that uses `now()` or `today()` gives another answer every day. A test gives it a clock:

```smalltalk
clock := DMNModel named: 'Clock'.
(clock addDecision: 'Weekend' type: 'boolean') expression: 'day of week(today()) in ("Saturday", "Sunday")'.
run := clock newRun.
run now: (DateAndTime year: 2026 month: 12 day: 26 hour: 12 minute: 0).
run valueOf: 'Weekend'. "true"
```
