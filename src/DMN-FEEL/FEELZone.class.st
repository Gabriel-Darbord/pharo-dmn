"
I am the time zone of a time: a fixed offset such as +02:00, or a place such as Europe/Paris.

	(FEELZone offset: 7200) printString. ""'+02:00'""
	FEELZone named: 'Europe/Paris'
"
Class {
	#name : 'FEELZone',
	#superclass : 'Object',
	#category : 'DMN-FEEL-Values',
	#package : 'DMN-FEEL',
	#tag : 'Values'
}

{ #category : 'accessing' }
FEELZone class >> greatestOffset [
	"Eighteen hours, in seconds. No text may name a greater one."

	^ 18 * 3600
]

{ #category : 'instance creation' }
FEELZone class >> named: aName [
	"Signal a FEELFailure when the system does not know the place."

	(#( 'Z' 'UTC' 'Etc/UTC' 'GMT' ) includes: aName) ifTrue: [ ^ FEELPlaceZone utcNamed: aName ].
	^ FEELPlaceZone named: aName
]

{ #category : 'instance creation' }
FEELZone class >> offset: seconds [

	^ FEELOffsetZone new setSeconds: seconds
]

{ #category : 'instance creation' }
FEELZone class >> utc [

	^ self offset: 0
]

{ #category : 'accessing' }
FEELZone >> feelName [
	"Answer the value of the property timezone, or nil."

	^ nil
]

{ #category : 'printing' }
FEELZone >> feelPrintOn: aStream [
	"Write what stands after the time in a text of FEEL."

	self subclassResponsibility
]

{ #category : 'accessing' }
FEELZone >> offsetAtLocal: seconds [
	"Answer the offset, in seconds, at a number of seconds since the start of 1970 on the clock of the zone."

	self subclassResponsibility
]

{ #category : 'accessing' }
FEELZone >> offsetAtUTC: seconds [
	"Answer the offset, in seconds, at a number of seconds since the start of 1970 in UTC."

	self subclassResponsibility
]

{ #category : 'printing' }
FEELZone >> printOn: aStream [

	self feelPrintOn: aStream
]
