"
I am the values of one input of a decision table, cut into DMNSegment by the constants in the cells below it.

For each rule I keep two sets of segments: those where the cell is true, and those where it can be true. They differ only for a cell that I cannot decide, because it uses more than its input and constants. A set of segments is an Integer with a bit for each segment. For each segment I keep the same facts as sets of rules.

Instance Variables
	input: a DMNInputColumn
	position: the place of the input in the table
	type: the FEELType of the values
	constants: the values that the cells compare the input with
	hasBounds: whether a cell asks for the order of the values
	hasNull: whether a cell mentions null, so that null is a case of its own
	segments: an Array of DMNSegment
	sure, possible: the two Arrays with a set of segments for each rule
	sureRules, possibleRules: the two Arrays with a set of rules for each segment
	obstacle: why I could not cut the values, or nil
	doubt: why some of my segments may never occur, or nil
	scope: the FEELScope that gives the constants their values
"
Class {
	#name : 'DMNAxis',
	#superclass : 'Object',
	#instVars : [
		'input',
		'position',
		'type',
		'constants',
		'hasBounds',
		'hasNull',
		'segments',
		'sure',
		'possible',
		'doubt',
		'obstacle',
		'scope',
		'sureRules',
		'possibleRules'
	],
	#category : 'DMN-Faults',
	#package : 'DMN',
	#tag : 'Faults'
}

{ #category : 'adding' }
DMNAxis >> addBound: aFEELNode [
	"A cell asks whether the input is less than the value of the node."

	hasBounds := true.
	self addValue: (aFEELNode valueIn: scope)
]

{ #category : 'adding' }
DMNAxis >> addConstant: aFEELNode [
	"A cell asks whether the input is the value of the node, or belongs to it when it is a range or a list."

	self addValue: (aFEELNode valueIn: scope)
]

{ #category : 'printing' }
DMNAxis >> addExampleIn: aSet to: aDictionary [
	"Put a value of the set where my input reads it."

	| path context |
	obstacle ifNotNil: [ ^ self ].
	path := input expression valuePath ifNil: [ ^ self ].
	context := aDictionary.
	path allButLast do: [ :each |
			(context at: each ifAbsent: [ nil ]) isDictionary ifFalse: [ context at: each put: OrderedDictionary new ].
			context := context at: each ].
	context at: path last put: (self segmentsIn: aSet) first value
]

{ #category : 'adding' }
DMNAxis >> addValue: aValue [

	aValue ifNil: [ ^ hasNull := true ].
	aValue feelType isList ifTrue: [ ^ aValue do: [ :each | self addValue: each ] ].
	(FEELType range includes: aValue) ifFalse: [ ^ constants add: aValue ].
	(#( '=' '!=' ) includes: aValue operator) ifFalse: [ hasBounds := true ].
	aValue start ifNotNil: [ :start | constants add: start ].
	aValue end ifNotNil: [ :end | constants add: end ]
]

{ #category : 'accessing' }
DMNAxis >> allSegments [
	"The set with every segment."

	^ (1 bitShift: segments size) - 1
]

{ #category : 'private' }
DMNAxis >> allows: aValue [
	"Say whether the column and its types take the value. Null is no wrong value."

	aValue ifNil: [ ^ true ].
	^ [
		  | value |
		  value := input expression staticType coerce: aValue in: scope run.
		  value := input type coerce: value in: scope run.
		  (input allow: value in: scope) isNotNil ]
		  on: FEELFailure , ArithmeticError
		  do: [ false ]
]

{ #category : 'private' }
DMNAxis >> cut [

	self findType.
	obstacle ifNotNil: [ ^ segments := { (DMNSegment from: nil to: nil with: nil) } ].
	segments := self segmentsOfType.
	hasNull ifTrue: [ segments := segments copyWith: (DMNSegment point: nil) ].
	segments := segments select: [ :each | self allows: each value ]
]

{ #category : 'accessing' }
DMNAxis >> doubt [

	^ doubt
]

{ #category : 'private' }
DMNAxis >> findType [
	"Without a type, the constants tell the type."

	type := input staticType structure.
	type isAny ifTrue: [
			type := constants ifEmpty: [ FEELType number ] ifNotEmpty: [ constants first feelType structure ].
			(constants allSatisfy: [ :each | each feelType class = type class ]) ifFalse: [
				^ obstacle := 'the cells hold values of several types' ] ].
	type finiteValues ifNotNil: [ ^ self ].
	type isLine ifFalse: [ ^ obstacle := 'values of the type {1} cannot be cut into pieces' format: { type name } ].
	constants := constants select: [ :each | each feelType class = type class ].
	(type haveOrder: constants) ifFalse: [ obstacle := 'the values in the cells have no order' ]
]

{ #category : 'initialization' }
DMNAxis >> initialize [

	super initialize.
	constants := OrderedCollection new.
	hasBounds := false.
	hasNull := false.
	scope := FEELScope run: FEELRun new bindings: Dictionary new
]

{ #category : 'accessing' }
DMNAxis >> input [

	^ input
]

{ #category : 'testing' }
DMNAxis >> isIdle [
	"Say whether every rule takes every value of mine."

	^ sure allSatisfy: [ :each | each = self allSegments ]
]

{ #category : 'testing' }
DMNAxis >> isOpenAt: anInteger [
	"Say whether I cannot decide the cell of the rule with this number."

	^ (sure at: anInteger) ~= (possible at: anInteger)
]

{ #category : 'printing' }
DMNAxis >> listOf: someSegments [

	^ ', ' join: (someSegments collect: [ :each | self literalOf: each value ])
]

{ #category : 'printing' }
DMNAxis >> literalOf: aValue [
	"Answer the value as it is written in a cell."

	| text |
	text := FEELType expressionOf: aValue.
	^ aValue feelType isTemporal | aValue feelType isDuration
		  ifTrue: [ '@"{1}"' format: { text } ]
		  ifFalse: [ text ]
]

{ #category : 'accessing' }
DMNAxis >> obstacle [

	^ obstacle
]

{ #category : 'private' }
DMNAxis >> piecesBeside: points [
	"Nobody asks for the order, so all other values are one piece."

	| pieces |
	pieces := points collect: [ :each | DMNSegment point: each ] as: Array.
	^ (self valueBeside: points) ifNil: [ pieces ] ifNotNil: [ :other | pieces copyWith: (DMNSegment from: nil to: nil with: other) ]
]

{ #category : 'private' }
DMNAxis >> piecesBetween: points [
	"Each point is a piece, and so is what stands before, between and after the points. Two neighbours have nothing between them."

	| pieces add |
	pieces := OrderedCollection new.
	add := [ :value :low :high | value ifNotNil: [ pieces add: (DMNSegment from: low to: high with: value) ] ].
	add value: (type valueBefore: points first) value: nil value: points first.
	points doWithIndex: [ :point :index |
			pieces add: (DMNSegment point: point).
			index < points size ifTrue: [
					| next |
					next := points at: index + 1.
					add value: (type valueBetween: point and: next) value: point value: next ] ].
	add value: (type valueAfter: points last) value: points last value: nil.
	^ pieces asArray
]

{ #category : 'accessing' }
DMNAxis >> position [

	^ position
]

{ #category : 'accessing' }
DMNAxis >> possible [
	"For each rule the segments where its cell is true, or can be."

	^ possible
]

{ #category : 'accessing' }
DMNAxis >> possibleRulesAt: anInteger [
	"The set of the rules that take the segment, or can take it."

	^ possibleRules at: anInteger
]

{ #category : 'private' }
DMNAxis >> readAllowedValues [
	"The allowed values of the column and of the types cut my values too."

	| tests |
	tests := input type allTests , input expression staticType allTests.
	input tests ifNotNil: [ :own | tests := tests copyWith: own ].
	(tests allSatisfy: [ :each | each addConstantsTo: self ]) ifFalse: [ doubt := 'has allowed values that cannot be listed' ].
	input expression valuePath ifNil: [ doubt := 'is computed, and may never have these values' ]
]

{ #category : 'private' }
DMNAxis >> rulesOf: someSets [
	"Turn the sets of segments of the rules into the sets of rules of the segments."

	^ (1 to: segments size)
		  collect: [ :index |
				  | rules |
				  rules := 0.
				  someSets doWithIndex: [ :set :rule | (set bitAt: index) = 1 ifTrue: [ rules := rules bitOr: (1 bitShift: rule - 1) ] ].
				  rules ]
		  as: Array
]

{ #category : 'printing' }
DMNAxis >> runsOf: someSegments [
	"Put the pieces together that touch each other. Two open pieces around a value do not touch: the value is missing."

	| runs |
	runs := OrderedCollection new.
	someSegments do: [ :each |
			(runs isNotEmpty and: [ runs last last touches: each ])
				ifTrue: [ runs last add: each ]
				ifFalse: [ runs add: (OrderedCollection with: each) ] ].
	^ runs
]

{ #category : 'accessing' }
DMNAxis >> segments [

	^ segments
]

{ #category : 'printing' }
DMNAxis >> segmentsIn: aSet [

	| found |
	found := OrderedCollection new.
	segments doWithIndex: [ :each :index | (aSet bitAt: index) = 1 ifTrue: [ found add: each ] ].
	^ found
]

{ #category : 'private' }
DMNAxis >> segmentsOfType [

	| points |
	type finiteValues ifNotNil: [ :values | ^ values collect: [ :each | DMNSegment point: each ] ].
	points := self sortedConstants.
	points ifEmpty: [ ^ { (DMNSegment from: nil to: nil with: type anyValue) } ].
	^ hasBounds
		  ifTrue: [ self piecesBetween: points ]
		  ifFalse: [ self piecesBeside: points ]
]

{ #category : 'private' }
DMNAxis >> segmentsThatPass: aFEELUnaryTests [

	| set |
	set := 0.
	segments doWithIndex: [ :each :index |
		(aFEELUnaryTests does: each value matchIn: scope) == true ifTrue: [ set := set bitOr: (1 bitShift: index - 1) ] ].
	^ set
]

{ #category : 'initialization' }
DMNAxis >> setInput: aDMNInputColumn position: anInteger conditions: someFEELUnaryTests [

	| areClear |
	input := aDMNInputColumn.
	position := anInteger.
	areClear := someFEELUnaryTests collect: [ :each | each addConstantsTo: self ].
	self readAllowedValues.
	self cut.
	obstacle ifNotNil: [ areClear := someFEELUnaryTests collect: [ :each | each isAny ] ].
	possible := someFEELUnaryTests with: areClear collect: [ :tests :isClear |
			            isClear
				            ifTrue: [ self segmentsThatPass: tests ]
				            ifFalse: [ self allSegments ] ].
	sure := possible with: areClear collect: [ :set :isClear |
			        isClear
				        ifTrue: [ set ]
				        ifFalse: [ 0 ] ].
	sureRules := self rulesOf: sure.
	possibleRules := self rulesOf: possible
]

{ #category : 'testing' }
DMNAxis >> sharesValueWith: anAxis [
	"Say whether one of us reads a part of what the other reads, so that our values depend on each other."

	| mine other size |
	mine := input expression valuePath ifNil: [ ^ false ].
	other := anAxis input expression valuePath ifNil: [ ^ false ].
	size := mine size min: other size.
	^ (mine first: size) asArray = (other first: size) asArray
]

{ #category : 'private' }
DMNAxis >> sortedConstants [

	| sorted |
	sorted := OrderedCollection new.
	(constants sorted: [ :a :b | (type is: b lessThan: a) not ]) do: [ :each |
		(sorted isEmpty or: [ type is: sorted last lessThan: each ]) ifTrue: [ sorted add: each ] ].
	^ sorted
]

{ #category : 'accessing' }
DMNAxis >> sure [
	"For each rule the segments where its cell is true."

	^ sure
]

{ #category : 'accessing' }
DMNAxis >> sureRulesAt: anInteger [
	"The set of the rules that take the segment."

	^ sureRules at: anInteger
]

{ #category : 'printing' }
DMNAxis >> textFrom: aSegment to: anotherSegment [

	| low high |
	aSegment == anotherSegment & aSegment isPoint ifTrue: [ ^ self literalOf: aSegment value ].
	low := aSegment low ifNotNil: [ :value | self literalOf: value ].
	high := anotherSegment high ifNotNil: [ :value | self literalOf: value ].
	low ifNil: [
			high ifNil: [ ^ 'not(null)' ].
			^ (anotherSegment isPoint
				   ifTrue: [ '<= ' ]
				   ifFalse: [ '< ' ]) , high ].
	high ifNil: [
			^ (aSegment isPoint
				   ifTrue: [ '>= ' ]
				   ifFalse: [ '> ' ]) , low ].
	^ '{1}{2}..{3}{4}' format: {
			  (aSegment isPoint
				   ifTrue: [ '[' ]
				   ifFalse: [ '(' ]).
			  low.
			  high.
			  (anotherSegment isPoint
				   ifTrue: [ ']' ]
				   ifFalse: [ ')' ]) }
]

{ #category : 'printing' }
DMNAxis >> textOf: aSet [
	"Answer a cell of FEEL that takes just the values of the set, or nil for all values."

	| found |
	aSet = self allSegments ifTrue: [ ^ nil ].
	found := self segmentsIn: aSet.
	found
		detect: [ :each | each isPoint not and: [ each low isNil and: [ each high isNil ] ] ]
		ifFound: [ ^ 'not({1})' format: { (self listOf: (segments reject: [ :each | found includes: each ])) } ].
	^ ', ' join: ((self runsOf: found) collect: [ :each | self textFrom: each first to: each last ])
]

{ #category : 'private' }
DMNAxis >> valueBeside: points [
	"Answer a value that is none of the points, or nil when there is none."

	(type valueAfter: points last) ifNotNil: [ :value | ^ value ].
	(type valueBefore: points first) ifNotNil: [ :value | ^ value ].
	points overlappingPairsDo: [ :low :high | (type valueBetween: low and: high) ifNotNil: [ :value | ^ value ] ].
	^ nil
]
