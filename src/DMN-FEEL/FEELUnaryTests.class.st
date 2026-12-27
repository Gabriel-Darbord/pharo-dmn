"
I am a cell of a decision table: one or more tests, or - for a cell that takes every value. I am true when one of the tests is.

	(FEELParser on: 'not(""a"", ""b"")') unaryTests

Instance Variables
	tests: an Array of FEELTest, or nil for -
	isNegated: whether the tests stand inside of not( )
"
Class {
	#name : 'FEELUnaryTests',
	#superclass : 'FEELNode',
	#instVars : [
		'tests',
		'isNegated'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
FEELUnaryTests class >> does: anInput matchAny: someTests in: aFEELScope [

	| result |
	result := false.
	someTests do: [ :each |
			| answer |
			answer := each does: anInput matchIn: aFEELScope.
			answer == true ifTrue: [ ^ true ].
			answer ifNil: [ result := nil ] ].
	^ result
]

{ #category : 'analysis' }
FEELUnaryTests >> addConstantsTo: anAxis [

	^ self isAny or: [ tests allSatisfy: [ :each | each addConstantsTo: anAxis ] ]
]

{ #category : 'accessing' }
FEELUnaryTests >> children [

	^ tests ifNil: [ #(  ) ]
]

{ #category : 'evaluating' }
FEELUnaryTests >> does: anInput matchIn: aFEELScope [
	"Answer true, false, or nil when no test is true and one has no answer."

	| result |
	self isAny ifTrue: [ ^ true ].
	result := FEELUnaryTests does: anInput matchAny: tests in: (aFEELScope with: '?' value: anInput).
	^ isNegated
		  ifTrue: [ result ifNotNil: [ result not ] ]
		  ifFalse: [ result ]
]

{ #category : 'evaluating' }
FEELUnaryTests >> evaluateIn: aFEELScope [

	^ self does: (aFEELScope at: '?' ifAbsent: [ nil ]) matchIn: aFEELScope
]

{ #category : 'testing' }
FEELUnaryTests >> isAny [
	"Say whether I am the test - that takes every value."

	^ tests isNil
]

{ #category : 'testing' }
FEELUnaryTests >> isNegated [

	^ isNegated
]

{ #category : 'initialization' }
FEELUnaryTests >> setTests: someTests isNegated: aBoolean [

	tests := someTests.
	isNegated := aBoolean
]

{ #category : 'accessing' }
FEELUnaryTests >> staticType [

	^ FEELType boolean
]

{ #category : 'accessing' }
FEELUnaryTests >> tests [

	^ tests
]
