"
I am the type of a function that has several signatures, such as abs, which takes a number or a duration. I may stand for every type that one of them may stand for.

	(FEELLibrary functionNamed: 'abs') feelType conformsTo: (FEELType functionFrom: { FEELType number } to: FEELType number) """"true""""

As a function type, I have the parameters of one of the signatures.

Instance Variables
	choices: the FEELFunctionType of each signature
"
Class {
	#name : 'FEELOverloadedType',
	#superclass : 'FEELFunctionType',
	#instVars : [
		'choices'
	],
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'comparing' }
FEELOverloadedType >> = anObject [

	^ super = anObject and: [ choices = anObject choices ]
]

{ #category : 'accessing' }
FEELOverloadedType >> choices [

	^ choices
]

{ #category : 'testing' }
FEELOverloadedType >> conformsTo: aType [

	^ choices anySatisfy: [ :each | each conformsTo: aType ]
]

{ #category : 'comparing' }
FEELOverloadedType >> hash [

	^ super hash bitXor: choices size
]

{ #category : 'initialization' }
FEELOverloadedType >> setChoices: someTypes [

	choices := someTypes.
	self setParameterTypes: someTypes last parameterTypes resultType: someTypes last resultType
]
