"
I test decision tables: their hit policies, and what they tell about the rules that matched.
"
Class {
	#name : 'DMNDecisionTableTest',
	#superclass : 'FEELTestCase',
	#category : 'DMN-Tests-Tables',
	#package : 'DMN-Tests',
	#tag : 'Tables'
}

{ #category : 'helpers' }
DMNDecisionTableTest >> table: aPolicy [
	"Two rules match 5, and only the first matches 15."

	^ DMNDecisionTable new
		  hitPolicy: aPolicy;
		  input: 'x' type: 'number';
		  output: 'y' type: 'number';
		  rule: #( '> 0' ) gives: #( '1' );
		  rule: #( '< 10' ) gives: #( '2' );
		  yourself
]

{ #category : 'tests' }
DMNDecisionTableTest >> testABooleanCellIsNotTrueForNull [
	"The cell true asks whether the input is true. It is no condition that is always true."

	| table |
	table := DMNDecisionTable new
		         input: 'Member' type: 'boolean';
		         output: 'Price';
		         rule: #( 'true' ) gives: #( '8' );
		         rule: #( 'false' ) gives: #( '10' );
		         yourself.
	self assertCollection: (table runWith: { ('Member' -> true) }) matchedNumbers asArray equals: #( 1 ).
	self assertEmpty: (table runWith: { ('Member' -> nil) }) matchedNumbers
]

{ #category : 'tests' }
DMNDecisionTableTest >> testAggregations [

	#( 'C+' 3 'C<' 1 'C>' 2 'C#' 2 ) pairsDo: [ :policy :value | self assert: (self valueOf: policy with: 5) equals: value ]
]

{ #category : 'tests' }
DMNDecisionTableTest >> testAny [

	| table |
	self assert: (self valueOf: 'ANY' with: 5) equals: nil.
	table := self table: 'ANY'.
	table rule: #( '5' ) gives: #( '1' ).
	self assert: (table runWith: { ('x' -> 15) }) value equals: 1
]

{ #category : 'tests' }
DMNDecisionTableTest >> testEveryCellHasItsValue [

	| table result |
	table := DMNDecisionTable new
		         input: 'age';
		         input: 'member';
		         output: 'price';
		         rule: #( '< 18' '-' ) gives: #( '5' );
		         rule: #( '>= 18' 'true' ) gives: #( '8' );
		         rule: #( '>= 18' 'false' ) gives: #( '10' );
		         yourself.
	result := table runWith: {
			          ('age' -> 40).
			          ('member' -> true) }.
	self assert: result value equals: 8.
	self assert: result inputs asArray equals: { 40. true }.
	self
		assert: (result rules collect: [ :each | each cells asArray ] as: Array)
		equals: #( #( false true ) #( true true ) #( true false ) ).
	self assert: (result rules collect: [ :each | each isMatch ] as: Array) equals: #( false true false )
]

{ #category : 'tests' }
DMNDecisionTableTest >> testFirst [

	| result |
	result := (self table: 'FIRST') runWith: { ('x' -> 5) }.
	self assert: result value equals: 1.
	self assert: (result selected collect: [ :each | each number ] as: Array) equals: #( 1 ).
	self assert: (self valueOf: 'FIRST' with: -1) equals: 2
]

{ #category : 'tests' }
DMNDecisionTableTest >> testNoRuleMatches [

	| table result |
	table := DMNDecisionTable new
		         input: 'x';
		         output: 'y';
		         rule: #( '> 0' ) gives: #( '1' );
		         yourself.
	result := table runWith: { ('x' -> 0) }.
	self assert: result value equals: nil.
	self assertEmpty: result matches.
	table outputs first default: '7'.
	self assert: (table runWith: { ('x' -> 0) }) value equals: 7
]

{ #category : 'tests' }
DMNDecisionTableTest >> testOutputOrder [

	| table |
	table := self table: 'OUTPUT ORDER'.
	table outputs first values: '2, 1'.
	self assert: (table runWith: { ('x' -> 5) }) value equals: #( 2 1 )
]

{ #category : 'tests' }
DMNDecisionTableTest >> testPriorityFollowsTheOutputValues [

	| table |
	table := self table: 'PRIORITY'.
	table outputs first values: '2, 1'.
	self assert: (table runWith: { ('x' -> 5) }) value equals: 2.
	table outputs first values: '1, 2'.
	self assert: (table runWith: { ('x' -> 5) }) value equals: 1
]

{ #category : 'tests' }
DMNDecisionTableTest >> testRuleOrderAndCollect [

	self assert: (self valueOf: 'RULE ORDER' with: 5) equals: #( 1 2 ).
	self assert: (self valueOf: 'COLLECT' with: 5) equals: #( 1 2 )
]

{ #category : 'tests' }
DMNDecisionTableTest >> testSeveralOutputs [

	| table |
	table := DMNDecisionTable new
		         input: 'x';
		         output: 'y';
		         output: 'z';
		         rule: #( '-' ) gives: #( '1' 'x + 1' );
		         yourself.
	self assert: (table runWith: { ('x' -> 5) }) value associations equals: {
			('y' -> 1).
			('z' -> 6) }
]

{ #category : 'tests' }
DMNDecisionTableTest >> testUnique [

	| result |
	self assert: (self valueOf: 'UNIQUE' with: 15) equals: 1.
	result := (self table: 'UNIQUE') runWith: { ('x' -> 5) }.
	self assert: result value equals: nil.
	self assert: result matchedNumbers asArray equals: #( 1 2 ).
	self assertEmpty: result selected
]

{ #category : 'tests' }
DMNDecisionTableTest >> testUnknownPolicy [

	self
		should: [ DMNDecisionTable new hitPolicy: 'BEST' ]
		raise: DMNError
		whoseDescriptionIncludes: 'BEST'
		description: 'The error names the policy'
]

{ #category : 'tests' }
DMNDecisionTableTest >> testValueOutsideTheAllowedOnes [

	| table result |
	table := self table: 'UNIQUE'.
	table inputs first values: '[0..100]'.
	self assert: (table runWith: { ('x' -> 50) }) value equals: 1.
	result := table runWith: { ('x' -> 500) }.
	self assert: result inputs first equals: nil
]

{ #category : 'tests' }
DMNDecisionTableTest >> testWrongNumberOfCells [

	self should: [ (self table: 'UNIQUE') rule: #( '1' '2' ) gives: #( '1' ) ] raise: DMNError.
	self should: [ (self table: 'UNIQUE') rule: #( '1' ) gives: #(  ) ] raise: DMNError
]

{ #category : 'helpers' }
DMNDecisionTableTest >> valueOf: aPolicy with: aNumber [

	^ ((self table: aPolicy) runWith: { ('x' -> aNumber) }) value
]
