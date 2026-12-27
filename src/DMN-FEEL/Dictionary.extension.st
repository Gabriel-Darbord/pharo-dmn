Extension { #name : 'Dictionary' }

{ #category : '*DMN-FEEL' }
Dictionary >> asFEELValue [
	"The names of a context are strings."

	| context |
	FEELRun countSteps: self size.
	context := OrderedDictionary new: self size.
	self keysAndValuesDo: [ :name :value | context at: name asString put: value asFEELValue ].
	^ context
]

{ #category : '*DMN-FEEL' }
Dictionary >> feelType [

	^ FEELType context
]
