"
I am a duration of years and months. My amount is a number of months.

	(FEELMonthsDuration months: 14) printString ""'P1Y2M'""
"
Class {
	#name : 'FEELMonthsDuration',
	#superclass : 'FEELDuration',
	#category : 'DMN-FEEL-Values',
	#package : 'DMN-FEEL',
	#tag : 'Values'
}

{ #category : 'instance creation' }
FEELMonthsDuration class >> from: aDate to: anotherDate [
	"Answer the whole months between two dates."

	| months |
	aDate daysSinceEpoch > anotherDate daysSinceEpoch ifTrue: [ ^ self amount: (self from: anotherDate to: aDate) amount negated ].
	months := anotherDate year - aDate year * 12 + anotherDate month - aDate month.
	anotherDate day < aDate day ifTrue: [ months := months - 1 ].
	^ self amount: months
]

{ #category : 'instance creation' }
FEELMonthsDuration class >> months: anInteger [

	^ self amount: anInteger
]

{ #category : 'printing' }
FEELMonthsDuration >> feelPrintOn: aStream [

	amount = 0 ifTrue: [ ^ aStream nextPutAll: 'P0M' ].
	amount negative ifTrue: [ aStream nextPut: $- ].
	aStream nextPut: $P.
	self years = 0 ifFalse: [
			aStream
				print: self years abs;
				nextPut: $Y ].
	self months = 0 ifFalse: [
			aStream
				print: self months abs;
				nextPut: $M ]
]

{ #category : 'accessing' }
FEELMonthsDuration >> feelType [

	^ FEELType monthsDuration
]

{ #category : 'accessing' }
FEELMonthsDuration >> months [

	^ amount rem: 12
]

{ #category : 'accessing' }
FEELMonthsDuration >> years [

	^ amount quo: 12
]
