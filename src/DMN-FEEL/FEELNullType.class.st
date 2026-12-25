"
I am the type of null, which has only this value.

	FEELType of: nil ""Null""
"
Class {
	#name : 'FEELNullType',
	#superclass : 'FEELType',
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'testing' }
FEELNullType >> conformsTo: aType [

	^ true
]

{ #category : 'testing' }
FEELNullType >> includes: aValue [

	^ aValue isNil
]

{ #category : 'accessing' }
FEELNullType >> name [

	^ 'Null'
]

{ #category : 'printing' }
FEELNullType >> print: aValue on: aStream [

	aStream nextPutAll: 'null'
]
