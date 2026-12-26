"
I am a comparison that leaves out its left side, such as < 10. My value is a range.

	(FEELParser on: '< 10') unaryTests
"
Class {
	#name : 'FEELComparisonTest',
	#superclass : 'FEELNode',
	#instVars : [
		'operator',
		'operand'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
FEELComparisonTest >> children [

	^ { operand }
]

{ #category : 'evaluating' }
FEELComparisonTest >> evaluateIn: aFEELScope [

	| value |
	value := operand valueIn: aFEELScope.
	(value isNil and: [ (#( '=' '!=' ) includes: operator) not ]) ifTrue: [ FEELFailure signal: 'The end of the range is null' ].
	^ FEELRange comparison: operator with: value
]

{ #category : 'analysis' }
FEELComparisonTest >> isConstant [

	^ self children allSatisfy: [ :each | each isConstant ]
]

{ #category : 'accessing' }
FEELComparisonTest >> operand [

	^ operand
]

{ #category : 'accessing' }
FEELComparisonTest >> operator [

	^ operator
]

{ #category : 'initialization' }
FEELComparisonTest >> setOperator: aString operand: aNode [

	operator := aString.
	operand := aNode
]

{ #category : 'accessing' }
FEELComparisonTest >> staticType [

	^ FEELType rangeOf: operand staticType
]
