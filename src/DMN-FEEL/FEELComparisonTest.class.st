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
	"Every value can be equal to another. The other operators need a value that has an order."

	| value |
	value := operand valueIn: aFEELScope.
	((#( '=' '!=' ) includes: operator) or: [ (FEELType is: value lessThan: value) isNotNil ]) ifFalse: [
		FEELFailure signal: (FEELType shortTextOf: value) , ' cannot be the end of a range' ].
	^ FEELRange comparison: operator with: value
]

{ #category : 'analysis' }
FEELComparisonTest >> isConstant [

	^ self children allSatisfy: [ :each | each isConstant ]
]

{ #category : 'testing' }
FEELComparisonTest >> isRange [

	^ true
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
