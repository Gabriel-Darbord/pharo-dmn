"
I am a part of a pattern. I match at one place of the text, and then ask the rest of the pattern whether it matches behind me. When it does not, I try my next choice.

	(FEELRegexParser on: 'a|b' flags: '') regex

My subclasses write match:at:then:.
"
Class {
	#name : 'FEELRegexNode',
	#superclass : 'Object',
	#category : 'DMN-FEEL-Patterns',
	#package : 'DMN-FEEL',
	#tag : 'Patterns'
}

{ #category : 'testing' }
FEELRegexNode >> isCharacters [

	^ false
]

{ #category : 'matching' }
FEELRegexNode >> match: aMatcher at: index then: aBlock [
	"Run the block with the index behind me for each way that I match, until it answers true. Answer whether it did."

	self subclassResponsibility
]
