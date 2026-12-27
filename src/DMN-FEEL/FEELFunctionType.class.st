"
I am the type of the functions with these parameters and this result.

	FEELType functionFrom: { FEELType number } to: FEELType string
"
Class {
	#name : 'FEELFunctionType',
	#superclass : 'FEELType',
	#instVars : [
		'parameterTypes',
		'resultType'
	],
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'instance creation' }
FEELFunctionType class >> default [
	"Answer the type of any function."

	^ default ifNil: [ default := self new setParameterTypes: nil resultType: FEELType any ]
]

{ #category : 'instance creation' }
FEELFunctionType class >> from: someTypes to: aType [

	^ self new setParameterTypes: someTypes asArray resultType: aType
]

{ #category : 'comparing' }
FEELFunctionType >> = anObject [

	^ super = anObject and: [ parameterTypes = anObject parameterTypes and: [ resultType = anObject resultType ] ]
]

{ #category : 'testing' }
FEELFunctionType >> conformsTo: aType [
	"A function may stand for another when it takes at least what the other takes, and answers at most what the other answers. Nobody knows what a function without a declared result answers, so it may stand for any result."

	| other |
	(super conformsTo: aType) ifFalse: [ ^ false ].
	other := aType structure.
	(other isAny or: [ other parameterTypes isNil ]) ifTrue: [ ^ true ].
	parameterTypes ifNil: [ ^ false ].
	parameterTypes size = other parameterTypes size ifFalse: [ ^ false ].
	FEELRun countSteps: parameterTypes size + 1.
	parameterTypes with: other parameterTypes do: [ :mine :theirs | (theirs conformsTo: mine) ifFalse: [ ^ false ] ].
	^ resultType isAny or: [ resultType conformsTo: other resultType ]
]

{ #category : 'comparing' }
FEELFunctionType >> hash [

	^ super hash bitXor: resultType hash
]

{ #category : 'operations' }
FEELFunctionType >> is: aValue equalTo: another [

	^ aValue == another
]

{ #category : 'testing' }
FEELFunctionType >> isFunction [

	^ true
]

{ #category : 'accessing' }
FEELFunctionType >> name [

	parameterTypes ifNil: [ ^ 'function' ].
	^ 'function<{1}> -> {2}' format: {
			  (', ' join: (parameterTypes collect: [ :each | each name ])).
			  resultType name }
]

{ #category : 'accessing' }
FEELFunctionType >> parameterTypes [
	"Answer nil for the type of any function."

	^ parameterTypes
]

{ #category : 'accessing' }
FEELFunctionType >> resultType [

	^ resultType
]

{ #category : 'initialization' }
FEELFunctionType >> setParameterTypes: someTypes resultType: aType [

	parameterTypes := someTypes.
	resultType := aType
]
