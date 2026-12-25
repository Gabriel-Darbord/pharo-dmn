Extension { #name : 'Date' }

{ #category : '*DMN-FEEL' }
Date >> asFEELValue [

	^ FEELDate year: self year month: self monthIndex day: self dayOfMonth
]
