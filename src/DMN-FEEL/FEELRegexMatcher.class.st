"
I hold one attempt to find a pattern in a text: the text, and what the groups have matched so far.

	(FEELRegex pattern: 'b+' flags: '') matcherOn: 'abb' run: FEELRun new

Instance Variables
	input: a String
	regex: a FEELRegex
	run: a FEELRun, which counts the steps
	starts, stops: for each group, the index of its first character and of the character after it, or nil
"
Class {
	#name : 'FEELRegexMatcher',
	#superclass : 'Object',
	#instVars : [
		'input',
		'regex',
		'run',
		'starts',
		'stops'
	],
	#category : 'DMN-FEEL-Patterns',
	#package : 'DMN-FEEL',
	#tag : 'Patterns'
}

{ #category : 'initialization' }
FEELRegexMatcher >> forgetGroups [

	starts := Array new: regex groupCount.
	stops := Array new: regex groupCount
]

{ #category : 'accessing' }
FEELRegexMatcher >> input [

	^ input
]

{ #category : 'matching' }
FEELRegexMatcher >> keep: number from: start to: stop while: aBlock [
	"Remember the group for the rest of the match, and take it back when the rest does not match."

	| oldStart oldStop |
	oldStart := starts at: number.
	oldStop := stops at: number.
	starts at: number put: start.
	stops at: number put: stop.
	aBlock value ifTrue: [ ^ true ].
	starts at: number put: oldStart.
	stops at: number put: oldStop.
	^ false
]

{ #category : 'matching' }
FEELRegexMatcher >> matchAt: index [
	"Answer the index behind the match, or nil when the pattern does not match here."

	self forgetGroups.
	regex root match: self at: index then: [ :next | ^ next ].
	^ nil
]

{ #category : 'enumerating' }
FEELRegexMatcher >> matchesDo: aBlock [
	"Run the block with the start of each match and the index behind it, from the left to the right."

	| index |
	index := 1.
	[ index <= (input size + 1) ] whileTrue: [
			(self matchAt: index) ifNil: [ index := index + 1 ] ifNotNil: [ :next |
					aBlock value: index value: next.
					index := next max: index + 1 ] ]
]

{ #category : 'accessing' }
FEELRegexMatcher >> regex [

	^ regex
]

{ #category : 'accessing' }
FEELRegexMatcher >> run [

	^ run
]

{ #category : 'initialization' }
FEELRegexMatcher >> setInput: aString regex: aFEELRegex run: aFEELRun [

	input := aString.
	regex := aFEELRegex.
	run := aFEELRun.
	self forgetGroups
]

{ #category : 'accessing' }
FEELRegexMatcher >> textOf: number [
	"Answer what the group has matched, or an empty text."

	^ (starts at: number) ifNil: [ '' ] ifNotNil: [ :start | input copyFrom: start to: (stops at: number) - 1 ]
]
