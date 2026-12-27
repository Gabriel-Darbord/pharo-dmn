Extension { #name : 'FEELType' }

{ #category : '*DMN-Tests' }
FEELType >> judge: aValue on: aStream [
	"Write the value in the form that the other engine writes too."

	self print: aValue on: aStream
]
