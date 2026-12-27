"
I am a time zone with a fixed offset from UTC.

	(FEELZone offset: 0) printString ""'Z'""

Instance Variables
	seconds: an Integer, positive to the east of Greenwich
"
Class {
	#name : 'FEELOffsetZone',
	#superclass : 'FEELZone',
	#instVars : [
		'seconds'
	],
	#category : 'DMN-FEEL-Values',
	#package : 'DMN-FEEL',
	#tag : 'Values'
}

{ #category : 'comparing' }
FEELOffsetZone >> = anObject [

	^ self class = anObject class and: [ seconds = anObject seconds ]
]

{ #category : 'printing' }
FEELOffsetZone >> feelPrintOn: aStream [

	seconds = 0 ifTrue: [ ^ aStream nextPut: $Z ].
	aStream
		nextPut: (seconds negative
				 ifTrue: [ $- ]
				 ifFalse: [ $+ ]);
		nextPutAll: (seconds abs // 3600 printPaddedWith: $0 to: 2);
		nextPut: $:;
		nextPutAll: (seconds abs // 60 \\ 60 printPaddedWith: $0 to: 2).
	seconds abs \\ 60 = 0 ifFalse: [
			aStream
				nextPut: $:;
				nextPutAll: (seconds abs \\ 60 printPaddedWith: $0 to: 2) ]
]

{ #category : 'comparing' }
FEELOffsetZone >> hash [

	^ seconds hash
]

{ #category : 'accessing' }
FEELOffsetZone >> offsetAtLocal: anInteger [

	^ seconds
]

{ #category : 'accessing' }
FEELOffsetZone >> offsetAtUTC: anInteger [

	^ seconds
]

{ #category : 'accessing' }
FEELOffsetZone >> seconds [

	^ seconds
]

{ #category : 'initialization' }
FEELOffsetZone >> setSeconds: anInteger [

	seconds := anInteger
]
