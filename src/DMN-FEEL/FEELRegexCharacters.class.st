"
I match one character of a set, such as a, \d or [a-z-[aeiou]].

	(FEELRegexParser on: '[^a-c]' flags: '') regex

Instance Variables
	tests: blocks that say whether a character belongs to a part of the set
	isNegated: whether the set starts with ^
	excluded: a FEELRegexCharacters that is taken away, or nil
"
Class {
	#name : 'FEELRegexCharacters',
	#superclass : 'FEELRegexNode',
	#instVars : [
		'tests',
		'isNegated',
		'excluded'
	],
	#category : 'DMN-FEEL-Patterns',
	#package : 'DMN-FEEL',
	#tag : 'Patterns'
}

{ #category : 'instance creation' }
FEELRegexCharacters class >> character: aCharacter [

	^ self test: [ :each | each = aCharacter ]
]

{ #category : 'instance creation' }
FEELRegexCharacters class >> test: aBlock [

	^ self new setTests: { aBlock } isNegated: false excluded: nil
]

{ #category : 'instance creation' }
FEELRegexCharacters class >> tests: someBlocks isNegated: aBoolean excluded: aSet [

	^ self new setTests: someBlocks isNegated: aBoolean excluded: aSet
]

{ #category : 'testing' }
FEELRegexCharacters >> includes: aCharacter ignoringCase: aBoolean [

	| found |
	found := self matches: aCharacter.
	(aBoolean and: [ found not ]) ifTrue: [
			found := (self matches: aCharacter asLowercase) or: [
				         (self matches: aCharacter asUppercase) or: [ self matches: aCharacter asLowercase asUppercase ] ] ].
	found = isNegated ifTrue: [ ^ false ].
	^ excluded isNil or: [ (excluded includes: aCharacter ignoringCase: aBoolean) not ]
]

{ #category : 'testing' }
FEELRegexCharacters >> isCharacters [

	^ true
]

{ #category : 'matching' }
FEELRegexCharacters >> match: aMatcher at: index then: aBlock [

	aMatcher run step.
	^ (self matchesOne: aMatcher at: index) and: [ aBlock value: index + 1 ]
]

{ #category : 'private' }
FEELRegexCharacters >> matches: aCharacter [

	^ tests anySatisfy: [ :each | each value: aCharacter ]
]

{ #category : 'matching' }
FEELRegexCharacters >> matchesOne: aMatcher at: index [

	^ index <= aMatcher input size and: [ self includes: (aMatcher input at: index) ignoringCase: aMatcher regex ignoresCase ]
]

{ #category : 'initialization' }
FEELRegexCharacters >> setTests: someBlocks isNegated: aBoolean excluded: aSet [

	tests := someBlocks.
	isNegated := aBoolean.
	excluded := aSet
]
