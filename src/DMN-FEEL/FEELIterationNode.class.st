"
I am the superclass of the nodes that go over lists. With several iterators, the last one turns fastest.

	(FEELParser on: 'for x in [1, 2], y in [x, 3] return x * y') expression
"
Class {
	#name : 'FEELIterationNode',
	#superclass : 'FEELNode',
	#instVars : [
		'iterators',
		'body'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
FEELIterationNode >> body [

	^ body
]

{ #category : 'accessing' }
FEELIterationNode >> children [

	^ iterators copyWith: body
]

{ #category : 'accessing' }
FEELIterationNode >> iterators [

	^ iterators
]

{ #category : 'enumerating' }
FEELIterationNode >> scopesIn: aFEELScope from: index do: aBlock [
	"Run the block with a scope for each choice of values."

	| iterator |
	index > iterators size ifTrue: [ ^ aBlock value: aFEELScope ].
	iterator := iterators at: index.
	iterator valuesIn: aFEELScope do: [ :value |
			aFEELScope run step.
			self scopesIn: (aFEELScope with: iterator name value: value) from: index + 1 do: aBlock ]
]

{ #category : 'initialization' }
FEELIterationNode >> setIterators: someIterators body: aNode [

	iterators := someIterators.
	body := aNode
]
