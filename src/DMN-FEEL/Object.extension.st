Extension { #name : 'Object' }

{ #category : '*DMN-FEEL' }
Object >> asFEELValue [
	"Answer the value of FEEL that stands for me. An object that FEEL has no value for cannot go into an expression."

	^ FEELException signal: ('FEEL has no value for an instance of {1}' format: { self class name })
]
