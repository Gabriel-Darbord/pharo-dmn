"
I match my part several times, as in a*, a{2,3} or a+?.

	(FEELRegexParser on: 'a{2,3}' flags: '') regex

Instance Variables
	part: a FEELRegexNode
	minimum: an Integer
	maximum: an Integer, or nil when there is no limit
	isLazy: whether fewer times are better
"
Class {
	#name : 'FEELRegexRepeat',
	#superclass : 'FEELRegexNode',
	#instVars : [
		'part',
		'minimum',
		'maximum',
		'isLazy'
	],
	#category : 'DMN-FEEL-Patterns',
	#package : 'DMN-FEEL',
	#tag : 'Patterns'
}

{ #category : 'matching' }
FEELRegexRepeat >> match: aMatcher at: index then: aBlock [

	part isCharacters ifFalse: [
			^ self
				  match: aMatcher
				  count: 0
				  at: index
				  then: aBlock ].
	^ isLazy
		  ifTrue: [ self matchFew: aMatcher at: index then: aBlock ]
		  ifFalse: [ self matchMany: aMatcher at: index then: aBlock ]
]

{ #category : 'private' }
FEELRegexRepeat >> match: aMatcher count: count at: index then: aBlock [
	"Each time costs many steps, because the calls stay open until the end of the match and take memory."

	| again |
	aMatcher run steps: 50.
	again := [
		         (maximum isNil or: [ count < maximum ]) and: [
				         part match: aMatcher at: index then: [ :next |
						         (next > index or: [ count < minimum ]) and: [
								         self
									         match: aMatcher
									         count: count + 1
									         at: next
									         then: aBlock ] ] ] ].
	count < minimum ifTrue: [ ^ again value ].
	^ isLazy
		  ifTrue: [ (aBlock value: index) or: again ]
		  ifFalse: [ again value or: [ aBlock value: index ] ]
]

{ #category : 'private' }
FEELRegexRepeat >> matchFew: aMatcher at: index then: aBlock [

	| count |
	count := 0.
	[
		aMatcher run step.
		(count >= minimum and: [ aBlock value: index + count ]) ifTrue: [ ^ true ].
		(maximum isNil or: [ count < maximum ]) and: [ part matchesOne: aMatcher at: index + count ] ] whileTrue: [ count := count + 1 ].
	^ false
]

{ #category : 'private' }
FEELRegexRepeat >> matchMany: aMatcher at: index then: aBlock [
	"One character at a time needs no nested calls: count how far the set goes, then go back."

	| count |
	count := 0.
	[ (maximum isNil or: [ count < maximum ]) and: [ part matchesOne: aMatcher at: index + count ] ] whileTrue: [
			aMatcher run step.
			count := count + 1 ].
	count to: minimum by: -1 do: [ :each |
			aMatcher run step.
			(aBlock value: index + each) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'initialization' }
FEELRegexRepeat >> setPart: aNode minimum: aMinimum maximum: aMaximum isLazy: aBoolean [

	part := aNode.
	minimum := aMinimum.
	maximum := aMaximum.
	isLazy := aBoolean
]
