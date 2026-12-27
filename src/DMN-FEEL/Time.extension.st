Extension { #name : 'Time' }

{ #category : '*DMN-FEEL' }
Time >> asFEELValue [

	^ FEELTime nanoseconds: self asSeconds * 1000000000 + self nanoSecond zone: nil
]
