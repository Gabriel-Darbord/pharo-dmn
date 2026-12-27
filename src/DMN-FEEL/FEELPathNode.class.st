"
I am the member of a value, such as person.name. On a list, I answer the member of each element.

	(FEELParser on: '{ a: 1 }.a') expression
"
Class {
	#name : 'FEELPathNode',
	#superclass : 'FEELNode',
	#instVars : [
		'target',
		'name'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
FEELPathNode >> children [

	^ { target }
]

{ #category : 'evaluating' }
FEELPathNode >> evaluateIn: aFEELScope [

	| value |
	value := target valueIn: aFEELScope.
	value feelType isList ifTrue: [
			aFEELScope run steps: value size.
			^ value collect: [ :each | self memberOf: each ifAbsent: [ nil ] ] ].
	^ self memberOf: value ifAbsent: [
			  FEELFailure signal: ('{1} has no member {2}' format: {
						   (FEELType shortTextOf: value).
						   name }) ]
]

{ #category : 'private' }
FEELPathNode >> memberOf: aValue ifAbsent: aBlock [

	^ aValue feelType property: name of: aValue ifAbsent: aBlock
]

{ #category : 'accessing' }
FEELPathNode >> name [

	^ name
]

{ #category : 'initialization' }
FEELPathNode >> setTarget: aNode name: aName [

	target := aNode.
	name := aName
]

{ #category : 'accessing' }
FEELPathNode >> staticType [

	^ target staticType memberTypeAt: name
]

{ #category : 'accessing' }
FEELPathNode >> target [

	^ target
]

{ #category : 'analysis' }
FEELPathNode >> valuePath [

	^ target valuePath ifNotNil: [ :path | path copyWith: name ]
]
