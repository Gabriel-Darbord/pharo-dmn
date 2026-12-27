"
I am the minus sign before a value.

	(FEELParser on: '-(1 + 2)') expression
"
Class {
	#name : 'FEELNegationNode',
	#superclass : 'FEELNode',
	#instVars : [
		'operand'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
FEELNegationNode >> children [

	^ { operand }
]

{ #category : 'evaluating' }
FEELNegationNode >> evaluateIn: aFEELScope [

	| value |
	value := operand valueIn: aFEELScope.
	^ value feelType negate: value
]

{ #category : 'analysis' }
FEELNegationNode >> isConstant [

	^ self children allSatisfy: [ :each | each isConstant ]
]

{ #category : 'testing' }
FEELNegationNode >> isPlainValue [

	^ operand isPlainValue
]

{ #category : 'accessing' }
FEELNegationNode >> operand [

	^ operand
]

{ #category : 'initialization' }
FEELNegationNode >> setOperand: aNode [

	operand := aNode
]

{ #category : 'accessing' }
FEELNegationNode >> staticType [

	^ operand staticType
]
