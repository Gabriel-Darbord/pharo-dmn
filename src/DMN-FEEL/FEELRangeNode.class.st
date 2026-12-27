"
I am a range with two ends, such as [1..10).

	(FEELParser on: '[1..10)') expression
"
Class {
	#name : 'FEELRangeNode',
	#superclass : 'FEELNode',
	#instVars : [
		'first',
		'last',
		'firstIncluded',
		'lastIncluded'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
FEELRangeNode >> children [

	^ {
		  first.
		  last }
]

{ #category : 'evaluating' }
FEELRangeNode >> evaluateIn: aFEELScope [

	| from to |
	from := first valueIn: aFEELScope.
	to := last valueIn: aFEELScope.
	(from isNil or: [ to isNil ]) ifTrue: [ FEELFailure signal: 'An end of the range is null' ].
	(FEELType is: to lessThan: from)
		ifNil: [ FEELFailure signal: 'The two ends of the range have no order' ]
		ifNotNil: [ :isBackwards | isBackwards ifTrue: [ FEELFailure signal: 'The end of the range comes before its start' ] ].
	^ FEELRange
		  from: from
		  included: firstIncluded
		  to: to
		  included: lastIncluded
]

{ #category : 'accessing' }
FEELRangeNode >> first [

	^ first
]

{ #category : 'testing' }
FEELRangeNode >> firstIncluded [

	^ firstIncluded
]

{ #category : 'analysis' }
FEELRangeNode >> isConstant [

	^ self children allSatisfy: [ :each | each isConstant ]
]

{ #category : 'testing' }
FEELRangeNode >> isRange [

	^ true
]

{ #category : 'accessing' }
FEELRangeNode >> last [

	^ last
]

{ #category : 'testing' }
FEELRangeNode >> lastIncluded [

	^ lastIncluded
]

{ #category : 'initialization' }
FEELRangeNode >> setFirst: aNode included: firstBoolean last: anotherNode included: lastBoolean [

	first := aNode.
	firstIncluded := firstBoolean.
	last := anotherNode.
	lastIncluded := lastBoolean
]

{ #category : 'accessing' }
FEELRangeNode >> staticType [

	^ FEELType rangeOf: first staticType
]
