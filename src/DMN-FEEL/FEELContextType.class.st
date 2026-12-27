"
I am the type of the contexts that have some members. A context may have more members than I name.

	FEELType contextOf: { 'full name' -> FEELType string }

Instance Variables
	members: an OrderedDictionary from the name of a member to its type
"
Class {
	#name : 'FEELContextType',
	#superclass : 'FEELType',
	#instVars : [
		'members'
	],
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'instance creation' }
FEELContextType class >> default [

	^ default ifNil: [ default := self members: OrderedDictionary new ]
]

{ #category : 'instance creation' }
FEELContextType class >> members: aDictionary [

	^ self new setMembers: aDictionary
]

{ #category : 'comparing' }
FEELContextType >> = anObject [

	^ super = anObject and: [ members = anObject members ]
]

{ #category : 'testing' }
FEELContextType >> accepts: aValue [
	"The members are looked at one by one, in convertMembersOf:."

	^ aValue feelType class = self class
]

{ #category : 'converting' }
FEELContextType >> coerce: aValue in: aFEELRun [

	^ (super coerce: aValue in: aFEELRun) ifNotNil: [ :context | self convertMembersOf: context in: aFEELRun ]
]

{ #category : 'converting' }
FEELContextType >> coerceElement: aValue in: aFEELRun [

	^ (super coerceElement: aValue in: aFEELRun) ifNotNil: [ :context | self convertMembersOf: context in: aFEELRun ]
]

{ #category : 'testing' }
FEELContextType >> conformsTo: aType [

	(super conformsTo: aType) ifFalse: [ ^ false ].
	aType isAny ifTrue: [ ^ true ].
	FEELRun countSteps: members size.
	aType structure members keysAndValuesDo: [ :name :type |
			(members includesKey: name) ifFalse: [ ^ false ].
			((members at: name) conformsTo: type) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'private' }
FEELContextType >> convertMembersOf: aContext in: aFEELRun [

	| converted |
	members isEmpty ifTrue: [ ^ aContext ].
	FEELRun countSteps: aContext size + members size.
	converted := aContext copy.
	members keysAndValuesDo: [ :name :type |
			| member |
			member := aContext at: name ifAbsent: [
					          FEELFailure signal: ('{1} has no member {2}' format: {
								           (FEELType shortTextOf: aContext).
								           name }) ].
			converted at: name put: (type coerce: member in: aFEELRun) ].
	^ converted
]

{ #category : 'comparing' }
FEELContextType >> hash [

	^ super hash bitXor: members size
]

{ #category : 'testing' }
FEELContextType >> includes: aValue [

	(self accepts: aValue) ifFalse: [ ^ false ].
	FEELRun countSteps: members size.
	members keysAndValuesDo: [ :name :type |
			| member |
			member := aValue at: name ifAbsent: [ ^ false ].
			(member isNil or: [ type includes: member ]) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'operations' }
FEELContextType >> is: aValue equalTo: another [

	aValue size = another size ifFalse: [ ^ false ].
	FEELRun countSteps: aValue size.
	aValue keysAndValuesDo: [ :name :value |
			| other |
			other := another at: name ifAbsent: [ ^ false ].
			(FEELType is: value sameAs: other) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'accessing' }
FEELContextType >> memberNames [

	^ members keys
]

{ #category : 'accessing' }
FEELContextType >> memberTypeAt: aName [

	^ members at: aName ifAbsent: [ FEELType any ]
]

{ #category : 'accessing' }
FEELContextType >> members [

	^ members
]

{ #category : 'accessing' }
FEELContextType >> name [

	members isEmpty ifTrue: [ ^ 'context' ].
	^ String streamContents: [ :stream |
			  stream nextPutAll: 'context<'.
			  members associations
				  do: [ :each |
						  stream
							  nextPutAll: each key;
							  nextPutAll: ': ';
							  nextPutAll: each value name ]
				  separatedBy: [ stream nextPutAll: ', ' ].
			  stream nextPut: $> ]
]

{ #category : 'printing' }
FEELContextType >> print: aValue on: aStream [

	FEELRun countSteps: aValue size.
	aStream nextPut: ${.
	aValue associations
		do: [ :each |
				self printKey: each key on: aStream.
				aStream nextPutAll: ': '.
				each value feelType store: each value on: aStream ]
		separatedBy: [ aStream nextPutAll: ', ' ].
	aStream nextPut: $}
]

{ #category : 'private' }
FEELContextType >> printKey: aName on: aStream [

	(aName isNotEmpty and: [ aName allSatisfy: [ :each | each isAlphaNumeric or: [ each = $_ or: [ each = Character space ] ] ] ])
		ifTrue: [ aStream nextPutAll: aName ]
		ifFalse: [ FEELType string store: aName on: aStream ]
]

{ #category : 'accessing' }
FEELContextType >> property: aName of: aValue ifAbsent: aBlock [

	^ aValue at: aName ifAbsent: aBlock
]

{ #category : 'initialization' }
FEELContextType >> setMembers: aDictionary [

	members := aDictionary
]
