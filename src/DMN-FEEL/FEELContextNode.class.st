"
I am a context, such as { a: 1, b: a + 1 }. Each entry sees the entries before it.

	(FEELParser on: '{ a: 1, b: a + 1 }') expression

Instance Variables
	entries: an Array of associations from a name to a FEELNode
"
Class {
	#name : 'FEELContextNode',
	#superclass : 'FEELNode',
	#instVars : [
		'entries'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
FEELContextNode >> children [

	^ entries collect: [ :each | each value ]
]

{ #category : 'accessing' }
FEELContextNode >> entries [

	^ entries
]

{ #category : 'evaluating' }
FEELContextNode >> evaluateIn: aFEELScope [

	| context inner |
	context := OrderedDictionary new.
	inner := aFEELScope inner: context.
	entries do: [ :each | context at: each key put: (each value valueIn: inner) ].
	^ context
]

{ #category : 'initialization' }
FEELContextNode >> setEntries: someAssociations [

	entries := someAssociations
]

{ #category : 'accessing' }
FEELContextNode >> staticType [

	^ FEELType contextOf: (entries collect: [ :each | each key -> each value staticType ])
]
