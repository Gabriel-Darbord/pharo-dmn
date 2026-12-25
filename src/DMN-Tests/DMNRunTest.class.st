"
I test the runs of a model: the values, the reasons of a null, and the calls from Pharo.
"
Class {
	#name : 'DMNRunTest',
	#superclass : 'FEELTestCase',
	#category : 'DMN-Tests-Model',
	#package : 'DMN-Tests',
	#tag : 'Model'
}

{ #category : 'helpers' }
DMNRunTest >> modelWith: aString type: aTypeName [

	| model |
	model := DMNModel named: 'm'.
	model addInput: 'x' type: 'number'.
	(model addDecision: 'y' type: aTypeName)
		requires: 'x';
		expression: aString.
	^ model
]

{ #category : 'tests' }
DMNRunTest >> testEachDecisionRunsOnce [

	| model count |
	count := 0.
	model := DMNModel named: 'm'.
	model addFunction: (FEELFunction named: 'tick' parameters: #(  ) do: [ count := count + 1 ]).
	(model addDecision: 'a' type: nil) expression: 'tick()'.
	(model addDecision: 'b' type: nil)
		requires: 'a';
		expression: 'a + a'.
	(model addDecision: 'c' type: nil)
		requires: 'a';
		requires: 'b';
		expression: 'a + b'.
	self assert: (model evaluate: 'c' with: {  }) equals: 3.
	self assert: count equals: 1
]

{ #category : 'tests' }
DMNRunTest >> testLimit [

	| run limits |
	limits := FEELLimits new
		          steps: 1000;
		          yourself.
	run := (self modelWith: 'count(for i in 1..1000000 return for j in 1..1000000 return i * j)' type: nil) newRun.
	run limits: limits.
	self should: [ run valueOf: 'y' ] raise: FEELLimitExceeded
]

{ #category : 'tests' }
DMNRunTest >> testMissingInput [
	"Input data without a value are null."

	| run |
	run := (self modelWith: 'x = null' type: 'boolean') runWith: {  }.
	self assert: (run valueOf: 'y').
	self assert: (run valueOf: 'x') equals: nil
]

{ #category : 'tests' }
DMNRunTest >> testOwnFunction [

	| model |
	model := self modelWith: 'tax rate("FR") * x' type: 'number'.
	self assert: (model evaluate: 'y' with: { ('x' -> 10) }) equals: nil.
	model addFunction:
		(FEELFunction named: 'tax rate' parameters: #( 'country' ) do: [ :country | country = 'FR' ifTrue: [ 1 / 5 ] ]).
	self assert: (model evaluate: 'y' with: { ('x' -> 10) }) equals: 2
]

{ #category : 'tests' }
DMNRunTest >> testRecursionWithoutEnd [

	| run |
	run := (self modelWith: '{ f: function(n) f(n + 1), r: f(x) }.r' type: nil) runWith: { ('x' -> 1) }.
	self should: [ run valueOf: 'y' ] raise: FEELLimitExceeded
]

{ #category : 'tests' }
DMNRunTest >> testTablesOfARun [

	| model run table |
	table := DMNDecisionTable new
		         input: 'x';
		         output: 'y';
		         rule: #( '3' ) gives: #( '"three"' );
		         yourself.
	model := self modelWith: '1' type: nil.
	(model decisionNamed: 'y') expression: table.
	run := model runWith: { ('x' -> 3) }.
	self assert: (run valueOf: 'y') equals: 'three'.
	self assert: (run tablesOf: 'y') size equals: 1.
	self assert: (run tablesOf: 'y') first matchedNumbers asArray equals: #( 1 )
]

{ #category : 'tests' }
DMNRunTest >> testTypeOfADecision [

	| run |
	run := (self modelWith: 'x + 1' type: 'string') runWith: { ('x' -> 3) }.
	self assert: (run valueOf: 'y') equals: nil.
	self assert: run problems first text hasText: 'string'.
	self assert: run problems first printString hasText: 'y'
]

{ #category : 'tests' }
DMNRunTest >> testTypeOfAnInput [

	| run |
	run := (self modelWith: 'x + 1' type: 'number') runWith: { ('x' -> 'three') }.
	self assert: (run valueOf: 'y') equals: nil.
	self assert: run problems first text hasText: 'number'
]

{ #category : 'tests' }
DMNRunTest >> testUnknownInput [

	self
		should: [ (self modelWith: 'x' type: nil) runWith: { ('z' -> 3) } ]
		raise: DMNError
		whoseDescriptionIncludes: 'z'
		description: 'The error names what is unknown'
]
