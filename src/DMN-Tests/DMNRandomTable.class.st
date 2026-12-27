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

	table input: (self nameAt: anInteger) type: (self typeFor: aSymbol).
	(random nextInteger: 5) = 1 ifTrue: [ table inputs last values: (self allowedValuesFor: aSymbol) ]
]

{ #category : 'private' }
DMNRandomTable >> allowedValuesFor: aSymbol [

	aSymbol = #boolean ifTrue: [ ^ self oneOf: #( 'true' 'true, false' ) ].
	aSymbol = #string ifTrue: [ ^ self oneOf: #( '"a", "b"' '"a", "b", "c", "d"' 'not("a")' ) ].
	aSymbol = #date ifTrue: [ ^ '>= @"2024-01-01"' ].
	aSymbol = #time ifTrue: [ ^ self oneOf: #( '>= @"12:00:00"' '@"00:00:00", @"23:59:59"' ) ].
	aSymbol = #timeInZone ifTrue: [ ^ '<= @"23:59:59Z"' ].
	aSymbol = #duration ifTrue: [ ^ '>= @"PT0S"' ].
	aSymbol = #dateAndTime ifTrue: [ ^ '> @"2024-03-31T00:30:00Z"' ].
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
	"In their order."

	aSymbol = #boolean ifTrue: [ ^ #( 'true' 'false' ) ].
	aSymbol = #string ifTrue: [ ^ #( '"a"' '"b"' '"c"' ) ].
	aSymbol = #date ifTrue: [ ^ #( 'date("2024-01-01")' '@"2024-01-02"' '@"2024-01-05"' ) ].
	aSymbol = #time ifTrue: [ ^ #( '@"00:00:00"' 'time("12:00:00")' '@"12:00:01"' '@"23:59:59"' ) ].
	aSymbol = #timeInZone ifTrue: [ ^ #( '@"00:00:00Z"' '@"12:00:00Z"' '@"23:59:59Z"' ) ].
	aSymbol = #duration ifTrue: [ ^ #( '@"PT0S"' '@"PT0.5S"' 'duration("PT1S")' '@"P1D"' ) ].
	aSymbol = #dateAndTime ifTrue: [
		^ #( '@"2024-03-31T00:30:00Z"' '@"2024-03-31T03:30:00@Europe/Paris"' '@"2024-03-31T03:30:01+02:00"' ) ].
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
	kinds := (1 to: (random nextInteger: 3))
		         collect: [ :index | self oneOf: #( number number boolean string date duration time timeInZone dateAndTime ) ]
		         as: Array.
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

{ #category : 'private' }
DMNRandomTable >> textsFor: aSymbol [
	"The values to try, in FEEL: each constant, and one before, between and after them."

	aSymbol = #boolean ifTrue: [ ^ #( 'true' 'false' ) ].
	aSymbol = #string ifTrue: [ ^ #( '""' '"a"' '"aa"' '"b"' '"bb"' '"c"' '"d"' ) ].
	aSymbol = #date ifTrue: [ ^ (1 to: 7) collect: [ :each | 'date("2023-12-31") + duration("P{1}D")' format: { (each - 1) } ] ].
	aSymbol = #time ifTrue: [
			^ #( '@"00:00:00"' '@"00:00:01"' '@"11:59:59"' '@"12:00:00"' '@"12:00:00.5"' '@"12:00:01"' '@"17:00:00"' '@"23:59:58"'
			     '@"23:59:59"' '@"23:59:59.9"' ) ].
	aSymbol = #timeInZone ifTrue: [
			^ #( '@"00:00:00+18:00"' '@"01:00:00+02:00"' '@"00:00:00Z"' '@"00:00:00"' '@"00:00:01"' '@"12:00:00+02:00"' '@"14:00:00+02:00"'
			     '@"12:00:00"' '@"17:00:00@Europe/Paris"' '@"23:59:59"' '@"18:59:59-05:00"' '@"19:00:00-05:00"' '@"23:59:59-18:00"' ) ].
	aSymbol = #duration ifTrue: [
		^ #( '@"-PT0.1S"' '@"PT0S"' '@"PT0.4S"' '@"PT0.5S"' '@"PT0.9S"' '@"PT1S"' '@"PT1.1S"' '@"P1D"' '@"P1DT0.1S"' ) ].
	aSymbol = #dateAndTime ifTrue: [
			^ #( '@"2024-03-30T23:00:00Z"' '@"2024-03-31T00:30:00Z"' '@"2024-03-31T01:30:00@Europe/Paris"'
			     '@"2024-03-31T00:30:00"' '@"2024-03-31T03:00:00+02:00"' '@"2024-03-31T01:00:00"' '@"2024-03-31T01:30:00Z"'
			     '@"2024-03-31T03:30:00"' '@"2024-03-31T03:30:01"' '@"2024-03-31T01:30:01Z"' '@"2024-04-01T00:00:00"'
			     '@"2024-04-01T00:00:00Z"' ) ].
	^ (1 to: 11) collect: [ :each | each printString , ' / 2' ]
]

{ #category : 'private' }
DMNRandomTable >> typeFor: aSymbol [

	aSymbol = #timeInZone ifTrue: [ ^ 'time' ].
	aSymbol = #duration ifTrue: [ ^ 'days and time duration' ].
	aSymbol = #dateAndTime ifTrue: [ ^ 'date and time' ].
	^ aSymbol asString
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
	found := (self textsFor: aSymbol) collect: [ :each | FEEL evaluate: each ] as: Array.
	^ (table rules anySatisfy: [ :each | (each conditions at: anInteger) includesSubstring: 'null' ])
		  ifTrue: [ found copyWith: nil ]
		  ifFalse: [ found ]
]
