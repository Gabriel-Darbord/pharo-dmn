"
I am a test such as x instance of number.

	(FEELParser on: '1 instance of number') expression
"
Class {
	#name : 'FEELInstanceOfNode',
	#superclass : 'FEELNode',
	#instVars : [
		'operand',
		'type'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
FEELInstanceOfNode >> children [

	^ { operand }
]

{ #category : 'evaluating' }
FEELInstanceOfNode >> evaluateIn: aFEELScope [

	^ type includes: (operand valueIn: aFEELScope)
]

{ #category : 'initialization' }
FEELInstanceOfNode >> setOperand: aNode type: aType [

	operand := aNode.
	type := aType
]

{ #category : 'accessing' }
FEELInstanceOfNode >> staticType [

	^ FEELType boolean
]

{ #category : 'accessing' }
FEELInstanceOfNode >> type [

	^ type
]
