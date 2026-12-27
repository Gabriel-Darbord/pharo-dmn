"
I am the time zone of a place, such as Europe/Paris. My offset depends on the date.

I read the rules from the files of the system, in /usr/share/zoneinfo. Windows has no such files. There, only the names of UTC are known.

	(FEELZone named: 'Europe/Paris') offsetAtLocal: 0 ""3600""

Instance Variables
	name: a String
	instants: the seconds since 1970, in UTC, at which the offset changed
	offsets: the offset after each instant
	firstOffset: the offset before the first instant
	rule: a FEELZoneRule for the time after the last instant, or nil
"
Class {
	#name : 'FEELPlaceZone',
	#superclass : 'FEELZone',
	#instVars : [
		'name',
		'instants',
		'offsets',
		'firstOffset',
		'rule'
	],
	#classInstVars : [
		'cache'
	],
	#category : 'DMN-FEEL-Values',
	#package : 'DMN-FEEL',
	#tag : 'Values'
}

{ #category : 'cleanup' }
FEELPlaceZone class >> cleanUp [

	cache := nil
]

{ #category : 'private' }
FEELPlaceZone class >> dataAt: aFileReference [
	"Answer the bytes of a time zone file, or nil."

	| data |
	aFileReference isFile ifFalse: [ ^ nil ].
	data := aFileReference binaryReadStreamDo: [ :stream | stream upToEnd ].
	^ (data size > 44 and: [ (data first: 4) = #[ 84 90 105 102 ] ]) ifTrue: [ data ]
]

{ #category : 'private' }
FEELPlaceZone class >> dataFor: aName [
	"Read only below the folders of time zones: the name may come from a stranger."

	(self isValidName: aName) ifTrue: [
			self directories do: [ :each |
					| data |
					data := self dataAt: each asFileReference / aName.
					data ifNotNil: [ ^ data ] ] ].
	^ FEELFailure signal: 'There is no time zone ' , aName
]

{ #category : 'accessing' }
FEELPlaceZone class >> directories [
	"The folders that may hold the time zone files of the system."

	^ #( '/usr/share/zoneinfo' '/var/db/timezone/zoneinfo' '/usr/lib/zoneinfo' '/usr/share/lib/zoneinfo' )
]

{ #category : 'testing' }
FEELPlaceZone class >> isValidName: aName [
	"Each part starts with a letter, and holds only letters, digits and _ + -."

	aName size > 64 ifTrue: [ ^ false ].
	(aName isEmpty or: [ aName last = $/ or: [ aName first = $/ ] ]) ifTrue: [ ^ false ].
	^ (aName splitOn: $/) allSatisfy: [ :part |
			  part isNotEmpty and: [
					  part first isLetter and: [
						  part allSatisfy: [ :each | each codePoint < 128 and: [ each isAlphaNumeric or: [ '_+-' includes: each ] ] ] ] ] ]
]

{ #category : 'instance creation' }
FEELPlaceZone class >> named: aName [

	cache ifNil: [ cache := Dictionary new ].
	^ cache at: aName ifAbsent: [
			  | zone |
			  zone := self new setName: aName data: (self dataFor: aName).
			  cache at: aName put: zone ]
]

{ #category : 'instance creation' }
FEELPlaceZone class >> utcNamed: aName [

	^ self new
		  setName: aName
		  instants: #(  )
		  offsets: #(  )
		  firstOffset: 0
		  rule: nil
]

{ #category : 'comparing' }
FEELPlaceZone >> = anObject [

	^ self class = anObject class and: [ name = anObject name ]
]

{ #category : 'accessing' }
FEELPlaceZone >> feelName [

	^ name
]

{ #category : 'printing' }
FEELPlaceZone >> feelPrintOn: aStream [

	aStream
		nextPut: $@;
		nextPutAll: name
]

{ #category : 'comparing' }
FEELPlaceZone >> hash [

	^ name hash
]

{ #category : 'accessing' }
FEELPlaceZone >> name [

	^ name
]

{ #category : 'accessing' }
FEELPlaceZone >> offsetAtLocal: seconds [
	"Where the clock goes back, one local time comes twice, and I take the first. Where it goes forward, I use the offset from before."

	| before after |
	before := self offsetAtUTC: seconds - 86400.
	after := self offsetAtUTC: seconds + 86400.
	(self offsetAtUTC: seconds - before) = before ifTrue: [ ^ before ].
	(self offsetAtUTC: seconds - after) = after ifTrue: [ ^ after ].
	^ before
]

{ #category : 'accessing' }
FEELPlaceZone >> offsetAtUTC: seconds [

	| index |
	index := instants findBinaryIndex: [ :each | seconds - each ] do: [ :found | found ] ifNone: [ :lower :upper | lower ].
	index = 0 ifTrue: [ ^ firstOffset ].
	index = instants size ifTrue: [ rule ifNotNil: [ ^ rule offsetAtUTC: seconds ] ].
	^ offsets at: index
]

{ #category : 'private' }
FEELPlaceZone >> readCountsFrom: aStream [

	aStream skip: 20.
	^ (1 to: 6) collect: [ :each | self readInteger: 4 from: aStream ]
]

{ #category : 'private' }
FEELPlaceZone >> readInteger: size from: aStream [

	| value |
	value := 0.
	size timesRepeat: [ value := value * 256 + aStream next ].
	^ value >= (1 bitShift: size * 8 - 1)
		  ifTrue: [ value - (1 bitShift: size * 8) ]
		  ifFalse: [ value ]
]

{ #category : 'initialization' }
FEELPlaceZone >> setName: aName data: aByteArray [
	"The format is that of RFC 8536. A file has a part with numbers of 4 bytes, then the same part with numbers of 8 bytes, then the rule for later years."

	| stream counts types indexes |
	stream := aByteArray readStream.
	counts := self readCountsFrom: stream.
	stream skip: (self sizeOfPart: counts).
	counts := self readCountsFrom: stream.
	instants := (1 to: (counts at: 4)) collect: [ :each | self readInteger: 8 from: stream ].
	indexes := stream next: (counts at: 4).
	types := (1 to: (counts at: 5)) collect: [ :each |
			         | offset |
			         offset := self readInteger: 4 from: stream.
			         stream skip: 2.
			         offset ].
	offsets := indexes asArray collect: [ :each | types at: each + 1 ].
	firstOffset := types first.
	stream skip: (counts at: 6) + ((counts at: 3) * 12) + (counts at: 2) + (counts at: 1) + 1.
	rule := FEELZoneRule fromString: (stream upTo: 10) asString.
	name := aName
]

{ #category : 'initialization' }
FEELPlaceZone >> setName: aName instants: someInstants offsets: someOffsets firstOffset: anInteger rule: aRule [

	name := aName.
	instants := someInstants.
	offsets := someOffsets.
	firstOffset := anInteger.
	rule := aRule
]

{ #category : 'private' }
FEELPlaceZone >> sizeOfPart: counts [

	^ (counts at: 4) * 5 + ((counts at: 5) * 6) + (counts at: 6) + ((counts at: 3) * 8) + (counts at: 2) + (counts at: 1)
]
