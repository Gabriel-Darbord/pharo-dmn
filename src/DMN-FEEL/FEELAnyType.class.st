"
I am the type Any. Every value belongs to me.

	FEELType any coerce: 'text' ""'text'""
"
Class {
	#name : 'FEELAnyType',
	#superclass : 'FEELType',
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'converting' }
FEELAnyType >> coerce: aValue in: aFEELRun [

	^ aValue
]

{ #category : 'testing' }
FEELAnyType >> includes: aValue [

	^ aValue isNotNil
]

{ #category : 'testing' }
FEELAnyType >> isAny [

	^ true
]

{ #category : 'accessing' }
FEELAnyType >> name [

	^ 'Any'
]
