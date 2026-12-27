Extension { #name : 'String' }

{ #category : '*DMN' }
String >> asDMNExpression [
	"I am a text of FEEL."

	^ DMNLiteral text: self
]

{ #category : '*DMN' }
String >> asDMNHitPolicy [

	^ DMNHitPolicy named: self
]
