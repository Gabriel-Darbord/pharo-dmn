Extension { #name : 'DateAndTime' }

{ #category : '*DMN-FEEL' }
DateAndTime >> asFEELValue [

	| seconds |
	seconds := self hour * 3600 + (self minute * 60) + self second.
	^ FEELDateAndTime
		  date: (FEELDate year: self year month: self month day: self dayOfMonth)
		  time: (FEELTime nanoseconds: seconds * 1000000000 + self nanoSecond zone: (FEELZone offset: self offset asSeconds))
]
