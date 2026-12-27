"
I call every function of the standard, and use every operator, with values that a stranger could choose to stop a program: lists that share their parts, so that a walk through them never ends, numbers with a huge exponent, and long strings.

Each must give a value, a FEELFailure, an ArithmeticError or a FEELLimitExceeded, and soon.

Instance Variables
	values: an OrderedDictionary from a name to a value
	outcomes: a Bag with how each call ended
"
Class {
	#name : 'FEELStrangeValuesTest',
	#superclass : 'FEELTestCase',
	#instVars : [
		'values',
		'outcomes'
	],
	#category : 'DMN-Tests-FEEL',
	#package : 'DMN-Tests',
	#tag : 'FEEL'
}

{ #category : 'asserting' }
FEELStrangeValuesTest >> assertEnds: aBlock with: someNames title: aString [

	| run title |
	title := aString , ' with ' , (', ' join: someNames).
	run := FEELRun limits: (FEELLimits new
			        steps: 100000;
			        yourself).
	[
		outcomes add: ([
				 run activeDo: [ aBlock value: run ].
				 #value ]
				 on: FEELFailure , ArithmeticError , FEELLimitExceeded
				 do: [ :error | error class name ]) ] valueWithin: 5 seconds onTimeout: [ self fail: title , ' did not end' ]
]

{ #category : 'asserting' }
FEELStrangeValuesTest >> assertExpressionEnds: aNode with: aName and: anotherName [

	self
		assertEnds: [ :run |
				| scope |
				scope := FEELScope run: run bindings: (Dictionary newFrom: {
							          ('a' -> (values at: aName)).
							          ('b' -> (values at: anotherName)) }).
				aNode valueIn: scope ]
		with: {
				aName.
				anotherName }
		title: aNode text
]

{ #category : 'asserting' }
FEELStrangeValuesTest >> assertFunctionEnds: aFunction with: someNames [

	self
		assertEnds: [ :run | aFunction valueWithArguments: (someNames collect: [ :each | values at: each ]) in: run ]
		with: someNames
		title: aFunction name
]

{ #category : 'running' }
FEELStrangeValuesTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'running' }
FEELStrangeValuesTest >> setUp [

	super setUp.
	outcomes := Bag new.
	values := OrderedDictionary new.
	values at: 'list' put: (self shared: #( 1 2 ) asFEELValue by: [ :part |
				 {
					 part.
					 part } ]).
	values at: 'empty list' put: (self shared: #(  ) by: [ :part |
				 {
					 part.
					 part } ]).
	values at: 'context' put: (self shared: OrderedDictionary new by: [ :part |
				 OrderedDictionary newFrom: {
						 ('a' -> part).
						 ('b' -> part) } ]).
	values at: 'lists' put: {
			(values at: 'list').
			(values at: 'list') }.
	values at: 'contexts' put: {
			(values at: 'context').
			(values at: 'context') }.
	values at: 'range' put: (FEELRange comparison: '=' with: (values at: 'list')).
	values at: 'huge' put: (Decimal fromString: '1E+999999999').
	values at: 'low' put: (Decimal fromString: '-1E+999000').
	values at: 'tiny' put: (Decimal fromString: '1E-999999999').
	values at: 'one' put: 1 asDecimal.
	values at: 'text' put: (String new: 1000000 withAll: $a).
	values at: 'texts' put: (Array new: 1000 withAll: (values at: 'text')).
	values at: 'day' put: (FEELDaysDuration days: 1).
	values at: 'date' put: (FEELDate year: 2024 month: 1 day: 1).
	values at: 'function' put: (FEEL evaluate: 'function(a, b) a = b')
]

{ #category : 'private' }
FEELStrangeValuesTest >> shared: aValue by: aBlock [
	"Answer a value with 40 levels. It has few parts, and more ways to them than anybody can walk."

	^ (1 to: 40) inject: aValue into: [ :part :level | aBlock value: part ]
]

{ #category : 'tests' }
FEELStrangeValuesTest >> testFunctions [

	FEELLibrary functions do: [ :function |
			| counts |
			counts := function signatures collect: [ :each | each parameters size ].
			values keysDo: [ :first |
					(counts includes: 1) ifTrue: [ self assertFunctionEnds: function with: { first } ].
					values keysDo: [ :second |
							(counts includes: 2) ifTrue: [
									self assertFunctionEnds: function with: {
											first.
											second } ].
							(counts includes: 3) ifTrue: [
									#( 'one' 'list' 'huge' 'low' 'text' 'function' ) do: [ :third |
											self assertFunctionEnds: function with: {
													first.
													second.
													third } ] ] ] ] ].
	"All these ends come, so that the values do reach the functions."
	#( value FEELFailure FEELLimitExceeded ) do: [ :each | self assert: (outcomes occurrencesOf: each) > 100 ]
]

{ #category : 'tests' }
FEELStrangeValuesTest >> testOperators [

	#( 'a + b' 'a - b' 'a * b' 'a / b' 'a ** b' '-a' 'a = b' 'a != b' 'a < b' 'a >= b' 'a between b and a' 'a in b' 'a in (b)'
	   'a in (= b, != b)' '[a..b]' 'a[b]' 'a[item = b]' 'a.b' 'a instance of list<list<list<number>>>'
	   'some x in a satisfies x = b' 'for x in a, y in b return x = y' 'for x in a..b return x' 'if a then b else a' ) do: [ :text |
			| node |
			node := (FEELParser on: text names: (FEELNames types: (Dictionary newFrom: {
							           ('a' -> FEELType any).
							           ('b' -> FEELType any) }))) expression.
			values keysDo: [ :first | values keysDo: [ :second | self assertExpressionEnds: node with: first and: second ] ] ].
	#( value FEELLimitExceeded ) do: [ :each | self assert: (outcomes occurrencesOf: each) > 100 ]
]
