"
I am the type of the ranges whose ends have one type.

	FEELType rangeOf: FEELType number
"
Class {
	#name : 'FEELRangeType',
	#superclass : 'FEELType',
	#instVars : [
		'elementType'
	],
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'instance creation' }
FEELRangeType class >> default [

	^ default ifNil: [ default := self of: FEELType any ]
]

{ #category : 'instance creation' }
FEELRangeType class >> of: aType [

	^ self new setElementType: aType
]

{ #category : 'comparing' }
FEELRangeType >> = anObject [

	^ super = anObject and: [ elementType = anObject elementType ]
]

{ #category : 'accessing' }
FEELRangeType >> elementType [
	"A for can go over a range."

	^ elementType
]

{ #category : 'comparing' }
FEELRangeType >> hash [

	^ super hash bitXor: elementType hash
]

{ #category : 'testing' }
FEELRangeType >> includes: aValue [

	aValue feelType class = self class ifFalse: [ ^ false ].
	^ {
		  aValue start.
		  aValue end } allSatisfy: [ :each | each isNil or: [ elementType includes: each ] ]
]

{ #category : 'operations' }
FEELRangeType >> is: aValue equalTo: another [

	^ aValue operator = another operator and: [
			  aValue startIncluded = another startIncluded and: [
					  aValue endIncluded = another endIncluded and: [
						  (FEELType is: aValue start sameAs: another start) and: [ FEELType is: aValue end sameAs: another end ] ] ] ]
]

{ #category : 'accessing' }
FEELRangeType >> memberNames [

	^ #( 'start' 'end' 'start included' 'end included' )
]

{ #category : 'accessing' }
FEELRangeType >> memberTypeAt: aName [

	^ (aName endsWith: 'included')
		  ifTrue: [ FEELType boolean ]
		  ifFalse: [ elementType ]
]

{ #category : 'accessing' }
FEELRangeType >> name [

	^ String streamContents: [ :stream | stream << 'range<' << elementType name << '>' ]
]

{ #category : 'accessing' }
FEELRangeType >> property: aName of: aValue ifAbsent: aBlock [

	aName = 'start' ifTrue: [ ^ aValue start ].
	aName = 'end' ifTrue: [ ^ aValue end ].
	aName = 'start included' ifTrue: [ ^ aValue startIncluded ].
	aName = 'end included' ifTrue: [ ^ aValue endIncluded ].
	^ aBlock value
]

{ #category : 'initialization' }
FEELRangeType >> setElementType: aType [

	elementType := aType
]
