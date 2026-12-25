"
I am the type of true and false.

	FEELType boolean includes: true ""true""
"
Class {
	#name : 'FEELBooleanType',
	#superclass : 'FEELType',
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'accessing' }
FEELBooleanType >> name [

	^ 'boolean'
]

{ #category : 'printing' }
FEELBooleanType >> print: aValue on: aStream [

	aStream print: aValue
]
