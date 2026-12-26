"
I am the type of the numbers, which are instances of Decimal with 34 digits.

	FEELType number add: '0.1' asDecimal to: '0.2' asDecimal ""0.3""
"
Class {
	#name : 'FEELNumberType',
	#superclass : 'FEELType',
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'operations' }
FEELNumberType >> add: left with: right [

	^ (self includes: right)
		  ifTrue: [ left + right ]
		  ifFalse: [ super add: left with: right ]
]

{ #category : 'analysis' }
FEELNumberType >> anyValue [

	^ 0 asDecimal
]

{ #category : 'operations' }
FEELNumberType >> divide: left by: right [

	^ (self includes: right)
		  ifTrue: [ left / right ]
		  ifFalse: [ super divide: left by: right ]
]

{ #category : 'operations' }
FEELNumberType >> is: aValue lessThan: another [

	^ aValue < another
]

{ #category : 'analysis' }
FEELNumberType >> isLine [

	^ true
]

{ #category : 'operations' }
FEELNumberType >> multiply: left by: right [

	(self includes: right) ifTrue: [ ^ left * right ].
	^ right feelType isDuration
		  ifTrue: [ right feelType multiply: right by: left ]
		  ifFalse: [ super multiply: left by: right ]
]

{ #category : 'accessing' }
FEELNumberType >> name [

	^ 'number'
]

{ #category : 'operations' }
FEELNumberType >> negate: aValue [

	^ aValue negated
]

{ #category : 'printing' }
FEELNumberType >> print: aValue on: aStream [
	"Write all digits where they are not too many, and an exponent otherwise."

	| number digits point |
	number := aValue reduce.
	number isZero ifTrue: [ ^ aStream nextPut: $0 ].
	number exponent abs > 100 ifTrue: [ ^ aStream print: number ].
	number negative ifTrue: [ aStream nextPut: $- ].
	digits := number coefficient abs printString.
	number exponent >= 0 ifTrue: [
			aStream nextPutAll: digits.
			^ number exponent timesRepeat: [ aStream nextPut: $0 ] ].
	point := digits size + number exponent.
	point > 0 ifTrue: [
			aStream nextPutAll: (digits first: point).
			aStream nextPut: $..
			^ aStream nextPutAll: (digits allButFirst: point) ].
	aStream nextPutAll: '0.'.
	point negated timesRepeat: [ aStream nextPut: $0 ].
	aStream nextPutAll: digits
]

{ #category : 'operations' }
FEELNumberType >> raise: left to: right [

	^ (self includes: right)
		  ifTrue: [ left raisedTo: right ]
		  ifFalse: [ super raise: left to: right ]
]

{ #category : 'operations' }
FEELNumberType >> subtract: left minus: right [

	^ (self includes: right)
		  ifTrue: [ left - right ]
		  ifFalse: [ super subtract: left minus: right ]
]

{ #category : 'analysis' }
FEELNumberType >> valueAfter: aValue [

	^ aValue + 1 > aValue
		  ifTrue: [ aValue + 1 ]
		  ifFalse: [ aValue + (aValue abs / 2) ]
]

{ #category : 'analysis' }
FEELNumberType >> valueBefore: aValue [
	"For a very large number, one less is the same number."

	^ aValue - 1 < aValue
		  ifTrue: [ aValue - 1 ]
		  ifFalse: [ aValue - (aValue abs / 2) ]
]

{ #category : 'analysis' }
FEELNumberType >> valueBetween: aValue and: another [

	| middle |
	middle := aValue + (another - aValue / 2).
	^ (aValue < middle and: [ middle < another ]) ifTrue: [ middle ]
]
