"
I test ranges in FEEL: how they are read, what they hold, and the functions that compare them.

	FEELRangeTest suite run
"
Class {
	#name : 'FEELRangeTest',
	#superclass : 'FEELTestCase',
	#category : 'DMN-Tests-FEEL',
	#package : 'DMN-Tests',
	#tag : 'FEEL'
}

{ #category : 'tests' }
FEELRangeTest >> testABracketAfterTheEndClosesTheRangeOrPicks [

	self assert: '3 in [1..3[' gives: false.
	self assert: '3 in [1..[2, 3][2]]' gives: true.
	self assert: '3 in [1..[2, 3][[1, 2][2]]]' gives: true.
	self assert: '[5, 6][[1, 2] = [1, 2]]' gives: #( 5 6 ) asFEELValue.
	self assert: '1 in [0...25]' gives: false
]

{ #category : 'tests' }
FEELRangeTest >> testAClosedEndIsInsideWithoutTheOtherEnd [
	"The formula of Table 78 for a point is an or: the closed end is enough."

	#( 'includes((>= 2), 2)' 'includes((<= 2), 2)' 'during(2, (>= 2))' 'during(2, (<= 2))' 'includes((>= "b"), "b")'
	   'includes((>= @"2024-01-01"), @"2024-01-01")' ) do: [ :each | self assert: each gives: true ].
	self assert: 'includes((> 2), 2)' gives: false.
	self assert: 'includes((>= 2), 1)' gives: false.
	#( 'includes((>= 2), 3)' 'includes((>= 2), [2..2])' ) do: [ :each |
		self assertReasonOf: (FEEL expression: each) hasText: 'order' ]
]

{ #category : 'tests' }
FEELRangeTest >> testAListIsNoPoint [

	self assertReasonOf: (FEEL expression: 'started by((0.25..10], [1, 2])') hasText: 'order'
]

{ #category : 'tests' }
FEELRangeTest >> testARangeNeedsEndsWithAnOrder [

	self assertReasonOf: (FEEL expression: '[1..null]') hasText: 'null'.
	#( '[3..1]' '[true..false]' '[[1]..[2]]' '[1.."a"]' ) do: [ :each | self assert: each gives: nil ]
]

{ #category : 'tests' }
FEELRangeTest >> testARangeWithOneEnd [

	self assert: '5 in range("[2..)")' gives: true.
	self assert: '2 in range("(..2]")' gives: true.
	self assert: '2 in range("(..2)")' gives: false.
	self assert: '(< 10).end' gives: 10.
	self assert: '(< 10).start' gives: nil
]

{ #category : 'tests' }
FEELRangeTest >> testAnUnknownEndMayNotMatter [
	"Table 50 of the standard: false and null is false."

	self assert: '1 between 2 and null' gives: false.
	self assert: '3 between 2 and null' gives: nil.
	self assert: '3 in (null, 3)' gives: true.
	self assert: '3 in (< null)' gives: nil
]

{ #category : 'tests' }
FEELRangeTest >> testComparingARangeWithOneEnd [

	self assert: 'before((< 3), [3..5])' gives: true.
	self assert: 'before((> 3), [3..5])' gives: nil
]

{ #category : 'tests' }
FEELRangeTest >> testComparingRangesAndPoints [

	self assert: 'before([1..3], (3..5])' gives: true.
	self assert: 'before([1..3], [3..5])' gives: false.
	self assert: 'meets([1..3], [3..5])' gives: true.
	self assert: 'includes([1..10], 5)' gives: true.
	self assert: 'overlaps([1..5], [3..8])' gives: true.
	self assert: 'during((1..5), [1..5])' gives: true.
	self assert: 'coincides(3, 3)' gives: true
]
