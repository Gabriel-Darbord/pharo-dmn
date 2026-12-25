"
I am a duration of days, hours, minutes and seconds. My amount is a number of nanoseconds.

	(FEELDaysDuration nanoseconds: 90 * 1000000000) printString. ""'PT1M30S'""
	(FEEL evaluate: 'duration(""P1DT2H"")') asDuration
"
Class {
	#name : 'FEELDaysDuration',
	#superclass : 'FEELDuration',
	#category : 'DMN-FEEL-Values',
	#package : 'DMN-FEEL',
	#tag : 'Values'
}

{ #category : 'instance creation' }
FEELDaysDuration class >> days: anInteger [

	^ self seconds: anInteger * 86400
]

{ #category : 'instance creation' }
FEELDaysDuration class >> nanoseconds: anInteger [

	^ self amount: anInteger
]

{ #category : 'instance creation' }
FEELDaysDuration class >> seconds: anInteger [

	^ self amount: anInteger * 1000000000
]

{ #category : 'converting' }
FEELDaysDuration >> asDuration [

	^ Duration seconds: 0 nanoSeconds: amount
]

{ #category : 'accessing' }
FEELDaysDuration >> days [

	^ self signed: self wholeSeconds // 86400
]

{ #category : 'printing' }
FEELDaysDuration >> feelPrintOn: aStream [

	| fraction |
	amount = 0 ifTrue: [ ^ aStream nextPutAll: 'PT0S' ].
	amount negative ifTrue: [ aStream nextPut: $- ].
	aStream nextPut: $P.
	self days = 0 ifFalse: [
			aStream
				print: self days abs;
				nextPut: $D ].
	amount \\ (86400 * 1000000000) = 0 ifTrue: [ ^ self ].
	aStream nextPut: $T.
	self hours = 0 ifFalse: [
			aStream
				print: self hours abs;
				nextPut: $H ].
	self minutes = 0 ifFalse: [
			aStream
				print: self minutes abs;
				nextPut: $M ].
	fraction := amount abs \\ 1000000000.
	(self seconds = 0 and: [ fraction = 0 ]) ifTrue: [ ^ self ].
	aStream print: self seconds abs.
	FEELTime midnight printFractionOf: fraction on: aStream.
	aStream nextPut: $S
]

{ #category : 'accessing' }
FEELDaysDuration >> feelType [

	^ FEELType daysDuration
]

{ #category : 'accessing' }
FEELDaysDuration >> hours [

	^ self signed: self wholeSeconds // 3600 \\ 24
]

{ #category : 'accessing' }
FEELDaysDuration >> minutes [

	^ self signed: self wholeSeconds // 60 \\ 60
]

{ #category : 'accessing' }
FEELDaysDuration >> nanoseconds [

	^ amount
]

{ #category : 'accessing' }
FEELDaysDuration >> seconds [

	^ self signed: self wholeSeconds \\ 60
]

{ #category : 'private' }
FEELDaysDuration >> signed: anInteger [

	^ amount negative
		  ifTrue: [ anInteger negated ]
		  ifFalse: [ anInteger ]
]

{ #category : 'accessing' }
FEELDaysDuration >> wholeSeconds [
	"The seconds of the duration, without its sign and without its fraction."

	^ amount abs // 1000000000
]
