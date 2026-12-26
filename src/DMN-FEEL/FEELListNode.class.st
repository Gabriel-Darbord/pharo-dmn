"
I am a list that is written in the expression, such as [1, 2, 3].

	(FEELParser on: '[1, 2, 3]') expression elements
"
Class {
	#name : 'FEELListNode',
	#superclass : 'FEELNode',
	#instVars : [
		'elements'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
FEELListNode >> children [

	^ elements
]

{ #category : 'accessing' }
FEELListNode >> elements [

	^ elements
]

{ #category : 'evaluating' }
FEELListNode >> evaluateIn: aFEELScope [

	^ elements collect: [ :each | each valueIn: aFEELScope ] as: Array
]

{ #category : 'analysis' }
FEELListNode >> isConstant [

	^ self children allSatisfy: [ :each | each isConstant ]
]

{ #category : 'initialization' }
FEELListNode >> setElements: someNodes [

	elements := someNodes
]

{ #category : 'accessing' }
FEELListNode >> staticType [
	"The first element stands for the others."

	^ elements isEmpty
		  ifTrue: [ FEELType list ]
		  ifFalse: [ FEELType listOf: elements first staticType ]
]
