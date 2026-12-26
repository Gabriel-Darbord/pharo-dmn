"
I am the type of the strings. I compare them by the code points of Unicode.

	FEELType string is: 'a' lessThan: 'b' ""true""
"
Class {
	#name : 'FEELStringType',
	#superclass : 'FEELType',
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'operations' }
FEELStringType >> add: left with: right [

	^ (self includes: right)
		  ifTrue: [ left , right ]
		  ifFalse: [ super add: left with: right ]
]

{ #category : 'analysis' }
FEELStringType >> anyValue [

	^ ''
]

{ #category : 'operations' }
FEELStringType >> is: aValue lessThan: another [

	1 to: (aValue size min: another size) do: [ :index |
			| mine other |
			mine := (aValue at: index) codePoint.
			other := (another at: index) codePoint.
			mine = other ifFalse: [ ^ mine < other ] ].
	^ aValue size < another size
]

{ #category : 'analysis' }
FEELStringType >> isLine [

	^ true
]

{ #category : 'accessing' }
FEELStringType >> name [

	^ 'string'
]

{ #category : 'printing' }
FEELStringType >> print: aValue on: aStream [

	aStream nextPutAll: aValue
]

{ #category : 'printing' }
FEELStringType >> store: aValue on: aStream [

	aStream nextPut: $".
	aValue do: [ :each |
			(each = $" or: [ each = $\ ]) ifTrue: [ aStream nextPut: $\ ].
			aStream nextPut: each ].
	aStream nextPut: $"
]

{ #category : 'analysis' }
FEELStringType >> valueAfter: aValue [

	^ aValue , 'a'
]

{ #category : 'analysis' }
FEELStringType >> valueBefore: aValue [

	^ aValue isEmpty ifFalse: [ '' ]
]

{ #category : 'analysis' }
FEELStringType >> valueBetween: aValue and: another [
	"The first value, with one more character that is small enough."

	#( 97 48 32 1 ) do: [ :each |
			| middle |
			middle := aValue , (String with: (Character value: each)).
			(self is: middle lessThan: another) ifTrue: [ ^ middle ] ].
	^ nil
]
