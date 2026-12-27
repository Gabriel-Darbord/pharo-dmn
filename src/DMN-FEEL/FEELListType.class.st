"
I am the type of the lists whose elements have one type.

	(FEELType listOf: FEELType number) coerce: 1 asDecimal ""a list with 1 in it""
"
Class {
	#name : 'FEELListType',
	#superclass : 'FEELType',
	#instVars : [
		'elementType'
	],
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'instance creation' }
FEELListType class >> default [

	^ default ifNil: [ default := self of: FEELType any ]
]

{ #category : 'instance creation' }
FEELListType class >> of: aType [

	^ self new setElementType: aType
]

{ #category : 'comparing' }
FEELListType >> = anObject [

	^ super = anObject and: [ elementType = anObject elementType ]
]

{ #category : 'converting' }
FEELListType >> coerce: aValue in: aFEELRun [

	aValue ifNil: [ ^ nil ].
	aValue feelType isList ifFalse: [ ^ { (elementType coerce: aValue in: aFEELRun) } ].
	^ self coerceElement: aValue in: aFEELRun
]

{ #category : 'converting' }
FEELListType >> coerceElement: aValue in: aFEELRun [
	"The conversions of the standard are for a whole value, so a list inside of a list of numbers does not become a number."

	aValue ifNil: [ ^ nil ].
	aValue feelType isList ifFalse: [ ^ self refuse: aValue ].
	elementType isAny ifTrue: [ ^ aValue ].
	FEELRun countSteps: aValue size.
	^ aValue collect: [ :each | elementType coerceElement: each in: aFEELRun ]
]

{ #category : 'testing' }
FEELListType >> conformsTo: aType [

	^ (super conformsTo: aType) and: [ aType isAny or: [ elementType conformsTo: aType elementType ] ]
]

{ #category : 'accessing' }
FEELListType >> elementType [

	^ elementType
]

{ #category : 'comparing' }
FEELListType >> hash [

	^ super hash bitXor: elementType hash
]

{ #category : 'testing' }
FEELListType >> includes: aValue [

	aValue feelType isList ifFalse: [ ^ false ].
	elementType isAny ifTrue: [ ^ true ].
	FEELRun countSteps: aValue size.
	^ aValue allSatisfy: [ :each | each isNil or: [ elementType includes: each ] ]
]

{ #category : 'operations' }
FEELListType >> is: aValue equalTo: another [
	"Lists may share their parts, so the walk may be much longer than the lists. The run counts each part of it."

	aValue size = another size ifFalse: [ ^ false ].
	FEELRun countSteps: aValue size.
	aValue with: another do: [ :mine :other | (FEELType is: mine sameAs: other) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'testing' }
FEELListType >> isList [

	^ true
]

{ #category : 'accessing' }
FEELListType >> memberNames [
	"A path on a list goes to each element."

	^ elementType memberNames
]

{ #category : 'accessing' }
FEELListType >> memberTypeAt: aName [

	^ self class of: (elementType memberTypeAt: aName)
]

{ #category : 'accessing' }
FEELListType >> name [

	^ elementType isAny
		  ifTrue: [ 'list' ]
		  ifFalse: [ String streamContents: [ :stream | stream << 'list<' << elementType name << '>' ] ]
]

{ #category : 'printing' }
FEELListType >> print: aValue on: aStream [

	FEELRun countSteps: aValue size.
	aStream nextPut: $[.
	aValue do: [ :each | each feelType store: each on: aStream ] separatedBy: [ aStream nextPutAll: ', ' ].
	aStream nextPut: $]
]

{ #category : 'initialization' }
FEELListType >> setElementType: aType [

	elementType := aType
]
