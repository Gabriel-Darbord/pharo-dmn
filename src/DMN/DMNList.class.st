"
I am a box with one expression in each line. My value is the list of their values.

Instance Variables
	elements: an Array of DMNExpression
"
Class {
	#name : 'DMNList',
	#superclass : 'DMNExpression',
	#instVars : [
		'elements'
	],
	#category : 'DMN-Expressions',
	#package : 'DMN',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
DMNList class >> kind [

	^ 'list'
]

{ #category : 'accessing' }
DMNList >> add: aDMNExpression [

	^ elements add: (self own: aDMNExpression)
]

{ #category : 'enumerating' }
DMNList >> children [

	^ elements
]

{ #category : 'accessing' }
DMNList >> elements [

	^ elements
]

{ #category : 'evaluating' }
DMNList >> evaluateIn: aFEELScope [

	^ elements collect: [ :each | each valueIn: aFEELScope ] as: Array
]

{ #category : 'initialization' }
DMNList >> initialize [

	super initialize.
	elements := OrderedCollection new
]

{ #category : 'private' }
DMNList >> typeOfParts [
	"The first element stands for the others."

	^ elements isEmpty
		  ifTrue: [ FEELType list ]
		  ifFalse: [ FEELType listOf: elements first staticType ]
]
