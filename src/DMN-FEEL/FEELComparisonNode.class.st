"
I am one of = != < <= > and >=.

	(FEELParser on: '1 < 2') expression
"
Class {
	#name : 'FEELComparisonNode',
	#superclass : 'FEELBinaryNode',
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
FEELComparisonNode class >> compare: aValue with: another by: anOperator [
	"Answer true, false, or nil when the values have no order."

	anOperator = '=' ifTrue: [ ^ FEELType is: aValue equalTo: another ].
	anOperator = '!=' ifTrue: [ ^ (FEELType is: aValue equalTo: another) ifNotNil: [ :isEqual | isEqual not ] ].
	anOperator = '<' ifTrue: [ ^ FEELType is: aValue lessThan: another ].
	anOperator = '>' ifTrue: [ ^ FEELType is: another lessThan: aValue ].
	anOperator = '<=' ifTrue: [ ^ self is: aValue atMost: another ].
	^ self is: another atMost: aValue
]

{ #category : 'evaluating' }
FEELComparisonNode class >> is: aValue atMost: another [

	^ (FEELType is: aValue lessThan: another) ifNotNil: [ :isLess | isLess or: [ FEELType is: aValue equalTo: another ] ]
]

{ #category : 'evaluating' }
FEELComparisonNode >> evaluateIn: aFEELScope [

	| first second |
	first := left valueIn: aFEELScope.
	second := right valueIn: aFEELScope.
	^ (self class compare: first with: second by: operator) ifNil: [
			  FEELFailure signal: ('I cannot compare {1} with {2}' format: {
						   (FEELType shortTextOf: first).
						   (FEELType shortTextOf: second) }) ]
]
