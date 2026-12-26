"
I make a decision table at random, with a set of values for each input that holds a value in each piece that the cells can cut. So trying all combinations of these values finds every fault of the table.

	(DMNRandomTable random: (Random seed: 7)) table

Instance Variables
	random: a Random. The same seed gives the same tables
	table: the DMNDecisionTable
	kinds: for each input the kind of its values, a symbol
	values: for each input the values to try
	isOpen: whether some cell uses a name that the table does not know, so that nobody can decide it before a run
"
Class {
	#name : 'DMNRandomTable',
	#superclass : 'Object',
	#instVars : [
		'random',
		'table',
		'values',
		'kinds',
		'isOpen'
	],
	#category : 'DMN-Tests-Analysis',
	#package : 'DMN-Tests',
	#tag : 'Analysis'
}

{ #category : 'instance creation' }
DMNRandomTable class >> random: aRandom [

	^ self new
		  setRandom: aRandom;
		  yourself
]

{ #category : 'private' }
DMNRandomTable >> addInput: aSymbol at: anInteger [

	table input: (self nameAt: anInteger) type: aSymbol asString.
	(random nextInteger: 5) = 1 ifTrue: [ table inputs last values: (self allowedValuesFor: aSymbol) ]
]

{ #category : 'private' }
DMNRandomTable >> allowedValuesFor: aSymbol [

	aSymbol = #boolean ifTrue: [ ^ self oneOf: #( 'true' 'true, false' ) ].
	aSymbol = #string ifTrue: [ ^ self oneOf: #( '"a", "b"' '"a", "b", "c", "d"' 'not("a")' ) ].
	aSymbol = #date ifTrue: [ ^ '>= @"2024-01-01"' ].
	^ self oneOf: #( '[1..4]' '> 2' '1, 2, 3' )
]

{ #category : 'private' }
DMNRandomTable >> cellFor: aSymbol [

	| choice |
	choice := random nextInteger: 20.
	choice <= 4 ifTrue: [ ^ '-' ].
	choice = 5 ifTrue: [ ^ 'null' ].
	choice = 6 ifTrue: [ ^ self openCellFor: aSymbol ].
	choice = 7 ifTrue: [ ^ 'not({1})' format: { (self testFor: aSymbol) } ].
	choice <= 10 ifTrue: [
			^ '{1}, {2}' format: {
					  (self testFor: aSymbol).
					  (self testFor: aSymbol) } ].
	^ self testFor: aSymbol
]

{ #category : 'private' }
DMNRandomTable >> constantsFor: aSymbol [

	aSymbol = #boolean ifTrue: [ ^ #( 'true' 'false' ) ].
	aSymbol = #string ifTrue: [ ^ #( '"a"' '"b"' '"c"' ) ].
	aSymbol = #date ifTrue: [ ^ #( 'date("2024-01-01")' '@"2024-01-02"' '@"2024-01-05"' ) ].
	^ #( '1' '2' '3' '4' '5' )
]

{ #category : 'accessing' }
DMNRandomTable >> isOpen [

	^ isOpen
]

{ #category : 'private' }
DMNRandomTable >> nameAt: anInteger [

	^ #( 'Age' 'Total cost' 'Kind' ) at: anInteger
]

{ #category : 'private' }
DMNRandomTable >> oneOf: aCollection [

	^ aCollection at: (random nextInteger: aCollection size)
]

{ #category : 'private' }
DMNRandomTable >> openCellFor: aSymbol [
	"Only a run knows the limit."

	isOpen := true.
	aSymbol = #boolean ifTrue: [ ^ '? = (limit > 2)' ].
	^ (self oneOf: #( '? = {1} or limit > 5' '? != {1} and limit > 2' )) format: { (self oneOf: (self constantsFor: aSymbol)) }
]

{ #category : 'private' }
DMNRandomTable >> pairOf: someConstants [
	"Two constants in their order."

	| first |
	first := random nextInteger: someConstants size - 1.
	^ {
		  (someConstants at: first).
		  (someConstants at: first + (random nextInteger: someConstants size - first)) }
]

{ #category : 'initialization' }
DMNRandomTable >> setRandom: aRandom [

	random := aRandom.
	isOpen := false.
	table := DMNDecisionTable new.
	table hitPolicy: (self oneOf: #( 'UNIQUE' 'UNIQUE' 'ANY' )).
	kinds := (1 to: (random nextInteger: 3)) collect: [ :index | self oneOf: #( number number boolean string date ) ] as: Array.
	kinds doWithIndex: [ :kind :index | self addInput: kind at: index ].
	table output: 'Result'.
	(random nextInteger: 6) timesRepeat: [
		table rule: (kinds collect: [ :each | self cellFor: each ]) gives: { (self oneOf: #( '1' '1.0' '2' )) } ].
	values := kinds collectWithIndex: [ :kind :index | self valuesFor: kind at: index ]
]

{ #category : 'accessing' }
DMNRandomTable >> table [

	^ table
]

{ #category : 'private' }
DMNRandomTable >> testFor: aSymbol [
	"A cell that asks about the input alone."

	| constants forms |
	constants := self constantsFor: aSymbol.
	aSymbol = #boolean ifTrue: [ ^ self oneOf: #( 'true' 'false' '? = true' '? != false' ) ].
	forms := #( '{1}' '{1}' '{1}' '< {1}' '<= {1}' '> {1}' '>= {1}' '[{1}..{2}]' '({1}..{2}]' '[{1}..{2})' '({1}..{2})' ']{1}..{2}['
	            '? >= {1}' '? > {1} and ? < {2}' '? < {1} or ? > {2}' '? between {1} and {2}' '? in ({1}, {2})' '? != {1}' '= {1}'
	            '[{1}, {2}]' '{2} >= ?' ).
	^ (self oneOf: forms) format: (self pairOf: constants)
]

{ #category : 'accessing' }
DMNRandomTable >> values [
	"For each input the values to try."

	^ values
]

{ #category : 'private' }
DMNRandomTable >> valuesFor: aSymbol at: anInteger [
	"Null is a case only where a cell speaks of it."

	| found |
	aSymbol = #boolean ifTrue: [ found := #( true false ) ].
	aSymbol = #string ifTrue: [ found := #( '' 'a' 'aa' 'b' 'bb' 'c' 'd' ) ].
	aSymbol = #date ifTrue: [
		found := (1 to: 7) collect: [ :each | FEEL evaluate: 'date("2023-12-31") + duration("P1D") * i' with: { ('i' -> (each - 1)) } ] ].
	aSymbol = #number ifTrue: [ found := (1 to: 11) collect: [ :each | FEEL evaluate: 'i / 2' with: { ('i' -> each) } ] ].
	^ (table rules anySatisfy: [ :each | (each conditions at: anInteger) includesSubstring: 'null' ])
		  ifTrue: [ found asArray copyWith: nil ]
		  ifFalse: [ found asArray ]
]
