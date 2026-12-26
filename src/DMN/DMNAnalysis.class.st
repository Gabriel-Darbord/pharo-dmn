"
I look for faults in a decision table before it runs: cases that no rule covers, and rules that overlap where the hit policy forbids it.

	table := DMNDecisionTable new
		input: 'Age' type: 'number';
		output: 'Price';
		rule: #( '< 18' ) gives: #( '5' );
		rule: #( '>= 18' ) gives: #( '10' );
		rule: #( '18' ) gives: #( '8' );
		yourself.
	(DMNAnalysis of: table) faults	""rules 2 and 3 overlap: Age 18""

The constants in the cells cut the values of each input into pieces, and all values of a piece get the same answer from every cell. So a case is a piece of each input, and I need to look at no other values. A cell that uses more than its input and constants cannot be decided: what depends on it is no fault but a doubt.

Instance Variables
	table: the DMNDecisionTable
	axes: a DMNAxis for each input
	links: pairs of axes that read the same value
	faults: the DMNFault that I am sure of
	doubts: a DMNDoubt for each question that I cannot answer
	steps: how many steps the search for uncovered cases has made
	covered: the states of this search that led to no uncovered case
	full: for each axis the rules that take every value of it and of the axes behind it
"
Class {
	#name : 'DMNAnalysis',
	#superclass : 'Object',
	#instVars : [
		'table',
		'axes',
		'faults',
		'doubts',
		'steps',
		'links',
		'covered',
		'full'
	],
	#category : 'DMN-Faults',
	#package : 'DMN',
	#tag : 'Faults'
}

{ #category : 'accessing' }
DMNAnalysis class >> maximumFindings [
	"A table with more faults than this is reported up to here."

	^ 1000
]

{ #category : 'accessing' }
DMNAnalysis class >> maximumSteps [
	"A search for uncovered cases that takes more steps than this is given up."

	^ 100000
]

{ #category : 'instance creation' }
DMNAnalysis class >> of: aDMNDecisionTable [

	^ self new
		  setTable: aDMNDecisionTable;
		  yourself
]

{ #category : 'private' }
DMNAnalysis >> add: aDMNFault at: someSets [

	self add: aDMNFault at: someSets doubting: #(  )
]

{ #category : 'private' }
DMNAnalysis >> add: aDMNFault at: someSets doubting: someReasons [
	"There is a set of segments for each of the first inputs. The other inputs can have any value."

	| sets reasons |
	sets := axes collectWithIndex: [ :axis :index | someSets at: index ifAbsent: [ axis allSegments ] ].
	(sets includes: 0) ifTrue: [ ^ self ].
	reasons := someReasons , (self doubtsAt: sets).
	aDMNFault
		table: table;
		setCases: (self casesAt: sets) example: (self exampleAt: sets).
	reasons ifEmpty: [ faults add: aDMNFault ] ifNotEmpty: [
			self addDoubt: ('perhaps {1}. {2}' format: {
						 aDMNFault text.
						 reasons first }) ]
]

{ #category : 'private' }
DMNAnalysis >> addDoubt: aString [

	doubts add: (DMNDoubt new
			 table: table;
			 text: aString;
			 yourself)
]

{ #category : 'private' }
DMNAnalysis >> casesAt: someSets [

	^ Array streamContents: [ :stream |
		  axes with: someSets do: [ :axis :set | (axis textOf: set) ifNotNil: [ :text | stream nextPut: axis input heading -> text ] ] ]
]

{ #category : 'private' }
DMNAnalysis >> compare: aDMNRule with: anotherDMNRule [

	| possible sure conflict |
	possible := axes collect: [ :each |
			            | set |
			            set := (each possible at: aDMNRule number) bitAnd: (each possible at: anotherDMNRule number).
			            set = 0 ifTrue: [ ^ self ].
			            set ].
	conflict := table hitPolicy conflictBetween: aDMNRule and: anotherDMNRule.
	conflict == false ifTrue: [ ^ self ].
	sure := axes collect: [ :each | (each sure at: aDMNRule number) bitAnd: (each sure at: anotherDMNRule number) ].
	(sure includes: 0) ifFalse: [
			| overlap |
			overlap := DMNOverlap new
				           rules: {
						           aDMNRule.
						           anotherDMNRule };
				           yourself.
			^ conflict
				  ifNil: [ self add: overlap at: sure doubting: { 'They may give different results' } ]
				  ifNotNil: [ self add: overlap at: sure ] ].
	self addDoubt: (String streamContents: [ :stream |
				 stream << ('rules {1} and {2} may overlap. ' format: {
						  aDMNRule number.
						  anotherDMNRule number }).
				 self
					 writeOpenCellsOf: {
							 aDMNRule.
							 anotherDMNRule }
					 on: stream ])
]

{ #category : 'private' }
DMNAnalysis >> countStep [
	"Answer false when the search takes too long."

	steps > self class maximumSteps ifTrue: [ ^ false ].
	steps := steps + 1.
	steps > self class maximumSteps ifFalse: [ ^ true ].
	self addDoubt: 'other cases may have no rule: there are too many to look at all'.
	^ false
]

{ #category : 'private' }
DMNAnalysis >> doubtRules: possibleRules at: someSets [

	| rules |
	rules := table rules select: [ :each | (possibleRules bitAt: each number) = 1 ].
	self add: DMNGap new at: someSets doubting: { (String streamContents: [ :stream | self writeOpenCellsOf: rules on: stream ]) }
]

{ #category : 'accessing' }
DMNAnalysis >> doubts [
	"A DMNDoubt for each question that I cannot decide."

	^ doubts
]

{ #category : 'private' }
DMNAnalysis >> doubtsAt: someSets [
	"Why this case may never occur."

	| isBound reasons |
	isBound := [ :axis | (someSets at: axis position) ~= axis allSegments ].
	reasons := axes select: [ :each | each doubt isNotNil and: [ isBound value: each ] ] thenCollect: [ :each |
			           '{1} {2}' format: {
					           each input heading.
					           each doubt } ].
	^ reasons , (links select: [ :pair | pair allSatisfy: isBound ] thenCollect: [ :pair |
			   '{1} and {2} depend on each other' format: {
					   pair first input heading.
					   pair second input heading } ])
]

{ #category : 'private' }
DMNAnalysis >> exampleAt: someSets [

	| example |
	example := OrderedDictionary new.
	axes with: someSets do: [ :axis :set | set = axis allSegments ifTrue: [ axis addExampleIn: set to: example ] ].
	axes with: someSets do: [ :axis :set | set = axis allSegments ifFalse: [ axis addExampleIn: set to: example ] ].
	^ example
]

{ #category : 'accessing' }
DMNAnalysis >> faults [
	"The DMNFault that I am sure of."

	^ faults
]

{ #category : 'private' }
DMNAnalysis >> findGaps [

	| rules |
	table hasDefault ifTrue: [ ^ self ].
	rules := (1 bitShift: table rules size) - 1.
	self prepareSearch: rules.
	self
		findGapsFrom: 1
		sure: rules
		possible: rules
		sets: #(  )
]

{ #category : 'private' }
DMNAnalysis >> findGapsFrom: anInteger sure: sureRules possible: possibleRules sets: someSets [
	"The sets are a case of the first inputs, and the rules are those that take this case, for sure or possibly. Look for values of the other inputs that no rule takes. Answer whether there are none."

	| state isCovered |
	(sureRules bitAnd: (full at: anInteger)) = 0 ifFalse: [ ^ true ].
	possibleRules = 0 ifTrue: [
			self add: DMNGap new at: someSets.
			^ false ].
	anInteger > axes size ifTrue: [
			self doubtRules: possibleRules at: someSets.
			^ false ].
	state := {
		         anInteger.
		         sureRules.
		         possibleRules }.
	(covered includes: state) ifTrue: [ ^ true ].
	self countStep ifFalse: [ ^ false ].
	isCovered := true.
	(self groupsOf: (axes at: anInteger) sure: sureRules possible: possibleRules) keysAndValuesDo: [ :rules :set |
			self isFull ifTrue: [ ^ false ].
			(self
				 findGapsFrom: anInteger + 1
				 sure: rules first
				 possible: rules second
				 sets: (someSets copyWith: set)) ifFalse: [ isCovered := false ] ].
	isCovered ifTrue: [ covered add: state ].
	^ isCovered
]

{ #category : 'private' }
DMNAnalysis >> findLinks [

	links := OrderedCollection new.
	axes combinations: 2 atATimeDo: [ :pair | (pair first sharesValueWith: pair second) ifTrue: [ links add: pair copy ] ]
]

{ #category : 'private' }
DMNAnalysis >> findOverlaps [

	table rules combinations: 2 atATimeDo: [ :pair |
			self isFull ifTrue: [ ^ self ].
			self compare: pair first with: pair second ]
]

{ #category : 'accessing' }
DMNAnalysis >> gaps [

	^ faults select: [ :each | each isGap ]
]

{ #category : 'private' }
DMNAnalysis >> groupsOf: aDMNAxis sure: sureRules possible: possibleRules [
	"Put the segments together that leave the same rules. Answer a dictionary from the pairs of rules to the sets of segments."

	| groups |
	groups := OrderedDictionary new.
	aDMNAxis segments withIndexDo: [ :segment :index |
			| rules |
			rules := {
				         (sureRules bitAnd: (aDMNAxis sureRulesAt: index)).
				         (possibleRules bitAnd: (aDMNAxis possibleRulesAt: index)) }.
			groups at: rules put: ((groups at: rules ifAbsent: [ 0 ]) bitOr: (1 bitShift: index - 1)) ].
	^ groups
]

{ #category : 'initialization' }
DMNAnalysis >> initialize [

	super initialize.
	faults := OrderedCollection new.
	doubts := OrderedCollection new.
	covered := Set new.
	steps := 0
]

{ #category : 'testing' }
DMNAnalysis >> isFull [
	"Say whether I have found so much that I stop."

	^ faults size + doubts size >= self class maximumFindings
]

{ #category : 'accessing' }
DMNAnalysis >> overlaps [

	^ faults reject: [ :each | each isGap ]
]

{ #category : 'private' }
DMNAnalysis >> prepareSearch: allRules [

	full := Array new: axes size + 1 withAll: allRules.
	axes reverseWithIndexDo: [ :each :index |
			| rules |
			rules := 0.
			each sure doWithIndex: [ :set :rule | set = each allSegments ifTrue: [ rules := rules bitOr: (1 bitShift: rule - 1) ] ].
			full at: index put: (rules bitAnd: (full at: index + 1)) ]
]

{ #category : 'printing' }
DMNAnalysis >> printOn: aStream [

	aStream << 'DMNAnalysis('.
	aStream
		print: faults size;
		<< ' faults, ';
		print: doubts size;
		<< ' doubts)'
]

{ #category : 'initialization' }
DMNAnalysis >> setTable: aDMNDecisionTable [

	table := aDMNDecisionTable.
	table prepareAnalysis.
	axes := table inputs asArray collectWithIndex: [ :input :index |
			        DMNAxis new
				        setInput: input position: index conditions: (table rules collect: [ :each | each tests at: index ] as: Array);
				        yourself ].
	self findLinks.
	self findOverlaps.
	self findGaps.
	self isFull ifTrue: [ self addDoubt: ('there may be more: I stop after {1} findings' format: { self class maximumFindings }) ]
]

{ #category : 'accessing' }
DMNAnalysis >> table [

	^ table
]

{ #category : 'private' }
DMNAnalysis >> writeOpenCellsOf: someRules on: aStream [
	"Name the cells of the rules that I cannot decide."

	someRules do: [ :rule |
			axes do: [ :axis |
					(axis isOpenAt: rule number) ifTrue: [
							aStream << ('It depends on the cell `{1}` of rule {2}, {3}' format: {
									 (rule conditions at: axis position) trimBoth.
									 rule number.
									 axis input heading }).
							axis obstacle ifNotNil: [ :obstacle | aStream << ' (' << obstacle << ')' ].
							^ self ] ] ]
]
