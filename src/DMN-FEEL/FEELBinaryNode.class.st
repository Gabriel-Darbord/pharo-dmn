"
I am the superclass of the nodes with an operator between two parts.

	(FEELParser on: '1 + 2') expression operator
"
Class {
	#name : 'FEELBinaryNode',
	#superclass : 'FEELNode',
	#instVars : [
		'operator',
		'left',
		'right'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
FEELBinaryNode >> children [

	^ {
		  left.
		  right }
]

{ #category : 'accessing' }
FEELBinaryNode >> left [

	^ left
]

{ #category : 'accessing' }
FEELBinaryNode >> operator [

	^ operator
]

{ #category : 'accessing' }
FEELBinaryNode >> right [

	^ right
]

{ #category : 'initialization' }
FEELBinaryNode >> setOperator: aString left: aNode right: anotherNode [

	operator := aString.
	left := aNode.
	right := anotherNode
]

{ #category : 'accessing' }
FEELBinaryNode >> staticType [

	^ FEELType boolean
]
