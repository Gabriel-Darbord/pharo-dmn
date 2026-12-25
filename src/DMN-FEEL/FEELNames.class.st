"
I am the names that a part of an expression can use, with their types. A name of FEEL may hold spaces and signs, so only somebody who knows the names can say where one ends.

	names := FEELNames types: { 'first name' -> FEELType string } asDictionary.
	names longestIn: 'first name + 1' at: 1 ""'first name'""

Instance Variables
	parent: the FEELNames around me, or nil
	types: a dictionary from names to types
	index: a dictionary from the first character of a name to the names, the longest first
"
Class {
	#name : 'FEELNames',
	#superclass : 'Object',
	#instVars : [
		'parent',
		'types',
		'index'
	],
	#category : 'DMN-FEEL-Parsing',
	#package : 'DMN-FEEL',
	#tag : 'Parsing'
}

{ #category : 'matching' }
FEELNames class >> endOf: aName in: aString at: position [
	"Answer the index of the last character of the name when it stands in the text at the position, or nil. A space of the name stands for any white space, and a word of the text is not cut."

	| index |
	index := position.
	aName do: [ :each |
			index > aString size ifTrue: [ ^ nil ].
			each = Character space
				ifTrue: [
						(self isSpace: (aString at: index)) ifFalse: [ ^ nil ].
						[ index <= aString size and: [ self isSpace: (aString at: index) ] ] whileTrue: [ index := index + 1 ] ]
				ifFalse: [
						(aString at: index) = each ifFalse: [ ^ nil ].
						index := index + 1 ] ].
	(index <= aString size and: [ (self isPart: aName last) and: [ self isPart: (aString at: index) ] ]) ifTrue: [ ^ nil ].
	^ index - 1
]

{ #category : 'testing' }
FEELNames class >> isPart: aCharacter [
	"Say whether the character may stand inside of a word."

	^ (self isStart: aCharacter) or: [ aCharacter codePoint = 183 or: [ aCharacter between: $0 and: $9 ] ]
]

{ #category : 'testing' }
FEELNames class >> isSpace: aCharacter [
	"The white space of the grammar."

	| code |
	code := aCharacter codePoint.
	^ code <= 32 or: [
			  code >= 133 and: [
					  code = 133 or: [
							  code = 160 or: [
									  code = 5760 or: [
										  code = 6158 or: [ (code between: 8192 and: 8205) or: [ #( 8232 8233 8239 8287 8288 12288 65279 ) includes: code ] ] ] ] ] ] ]
]

{ #category : 'testing' }
FEELNames class >> isStart: aCharacter [
	"Say whether a name may start with the character."

	| code |
	code := aCharacter codePoint.
	code < 128 ifTrue: [ ^ aCharacter isLetter or: [ aCharacter = $_ ] ].
	^ code >= 192 and: [ code ~= 215 and: [ code ~= 247 and: [ (self isSpace: aCharacter) not ] ] ]
]

{ #category : 'instance creation' }
FEELNames class >> none [

	^ self types: Dictionary new
]

{ #category : 'converting' }
FEELNames class >> normalize: aString [
	"A name is the same with one space or with many."

	| words |
	(aString anySatisfy: [ :each | self isSpace: each ]) ifFalse: [ ^ aString ].
	words := aString splitOn: [ :each | self isSpace: each ].
	^ ' ' join: (words reject: [ :each | each isEmpty ])
]

{ #category : 'instance creation' }
FEELNames class >> types: aDictionary [
	"The dictionary goes from names to types. The functions of FEEL are in reach too."

	^ self new setTypes: aDictionary parent: FEELLibrary names
]

{ #category : 'accessing' }
FEELNames >> at: aName put: aType [

	types at: aName put: aType.
	index := nil
]

{ #category : 'nesting' }
FEELNames >> forElementsOf: aType [
	"Answer the names inside of a filter: the element is item, and its members are in reach by their own names."

	| element members |
	element := aType elementType.
	members := Dictionary new.
	element memberNames do: [ :each | members at: each put: (element memberTypeAt: each) ].
	^ (self with: 'item' type: element) inner: members
]

{ #category : 'private' }
FEELNames >> index [

	index ifNotNil: [ ^ index ].
	index := Dictionary new.
	types keysDo: [ :each | each isEmpty ifFalse: [ (index at: each first ifAbsentPut: [ OrderedCollection new ]) add: each ] ].
	index do: [ :names | names sort: [ :a :b | a size > b size ] ].
	^ index
]

{ #category : 'nesting' }
FEELNames >> inner: aDictionary [

	^ self class new setTypes: aDictionary parent: self
]

{ #category : 'matching' }
FEELNames >> longestIn: aString at: position [
	"Answer the longest of the names that stands in the text at the position, or nil."

	| outer |
	outer := parent ifNotNil: [ parent longestIn: aString at: position ].
	(self index at: (aString at: position) ifAbsent: [ ^ outer ]) do: [ :name |
			(outer isNotNil and: [ outer size >= name size ]) ifTrue: [ ^ outer ].
			(self class endOf: name in: aString at: position) ifNotNil: [ ^ name ] ].
	^ outer
]

{ #category : 'initialization' }
FEELNames >> setTypes: aDictionary parent: aFEELNames [

	parent := aFEELNames.
	types := aDictionary
]

{ #category : 'accessing' }
FEELNames >> typeOf: aName [
	"Answer nil for a name that is not in reach."

	^ types at: aName ifAbsent: [ parent ifNotNil: [ parent typeOf: aName ] ]
]

{ #category : 'nesting' }
FEELNames >> with: aName type: aType [

	^ self inner: (Dictionary with: aName -> aType)
]
