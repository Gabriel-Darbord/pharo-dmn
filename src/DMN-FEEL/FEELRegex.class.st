"
I am a pattern for the functions matches, replace and split. The standard takes the regular expressions of XPath, with the flags s, m, i, x and q. They have back references and sets such as [a-z-[aeiou]], which the package Regex of Pharo does not know.

	(FEELRegex pattern: '(b)(.)' flags: 'i') replaceIn: 'abcABC' by: '$2$1' run: FEELRun new ""'acbACB'""

I try the choices one after the other, and count each trial as a step of the run, so a pattern that takes too long stops at the limit.

Instance Variables
	root: a FEELRegexNode
	groupCount: how many pairs of brackets keep what they matched
	ignoresCase, isMultiline, dotMatchesAll: the flags i, m and s
"
Class {
	#name : 'FEELRegex',
	#superclass : 'Object',
	#instVars : [
		'root',
		'groupCount',
		'ignoresCase',
		'isMultiline',
		'dotMatchesAll'
	],
	#category : 'DMN-FEEL-Patterns',
	#package : 'DMN-FEEL',
	#tag : 'Patterns'
}

{ #category : 'instance creation' }
FEELRegex class >> pattern: aString flags: anotherString [
	"Signal a FEELFailure for a wrong pattern or an unknown flag."

	^ (FEELRegexParser on: aString flags: anotherString) regex
]

{ #category : 'testing' }
FEELRegex >> dotMatchesAll [

	^ dotMatchesAll
]

{ #category : 'accessing' }
FEELRegex >> groupCount [

	^ groupCount
]

{ #category : 'testing' }
FEELRegex >> ignoresCase [

	^ ignoresCase
]

{ #category : 'matching' }
FEELRegex >> isFoundIn: aString run: aFEELRun [
	"Say whether the pattern matches somewhere in the text."

	(self matcherOn: aString run: aFEELRun) matchesDo: [ :start :next | ^ true ].
	^ false
]

{ #category : 'testing' }
FEELRegex >> isMultiline [

	^ isMultiline
]

{ #category : 'matching' }
FEELRegex >> matcherOn: aString run: aFEELRun [

	^ FEELRegexMatcher new setInput: aString regex: self run: aFEELRun
]

{ #category : 'private' }
FEELRegex >> partsOf: replacement [
	"Answer the texts of the replacement, and the numbers of the groups between them. $0 is the whole match."

	| stream text parts |
	stream := replacement readStream.
	text := WriteStream on: String new.
	parts := OrderedCollection new.
	[ stream atEnd ] whileFalse: [
			| character |
			character := stream next.
			character = $\
				ifTrue: [
						character := stream next.
						(character = $\ or: [ character = $$ ]) ifFalse: [ FEELFailure signal: 'A \ in the replacement needs a \ or a $ after it' ].
						text nextPut: character ]
				ifFalse: [
						character = $$
							ifFalse: [ text nextPut: character ]
							ifTrue: [
									parts add: text contents.
									text := WriteStream on: String new.
									parts add: (self readGroupFrom: stream) ] ] ].
	parts add: text contents.
	^ parts
]

{ #category : 'private' }
FEELRegex >> readGroupFrom: aStream [
	"Take as many digits as make the number of a group. A group that the pattern does not have gives an empty text."

	| number |
	(aStream atEnd or: [ aStream peek isDigit not ]) ifTrue: [ FEELFailure signal: 'A $ in the replacement needs a number after it' ].
	number := aStream next digitValue.
	[ aStream atEnd not and: [ aStream peek isDigit and: [ number * 10 + aStream peek digitValue <= groupCount ] ] ] whileTrue: [
		number := number * 10 + aStream next digitValue ].
	^ number <= groupCount
		  ifTrue: [ number ]
		  ifFalse: [ '' ]
]

{ #category : 'private' }
FEELRegex >> refuseEmptyMatch: aFEELRun [
	"XPath does not replace a pattern that matches the empty text."

	(self isFoundIn: '' run: aFEELRun) ifTrue: [ FEELFailure signal: 'The pattern matches an empty text' ]
]

{ #category : 'matching' }
FEELRegex >> replaceIn: aString by: replacement run: aFEELRun [

	| matcher parts end |
	self refuseEmptyMatch: aFEELRun.
	parts := self partsOf: replacement.
	matcher := self matcherOn: aString run: aFEELRun.
	end := 1.
	^ String streamContents: [ :stream |
			  matcher matchesDo: [ :start :next |
					  stream nextPutAll: (aString copyFrom: end to: start - 1).
					  parts do: [ :each |
							  | text |
							  text := each isString
								          ifTrue: [ each ]
								          ifFalse: [
										          each = 0
											          ifTrue: [ aString copyFrom: start to: next - 1 ]
											          ifFalse: [ matcher textOf: each ] ].
							  stream nextPutAll: (aFEELRun written: text) ].
					  end := next ].
			  stream nextPutAll: (aString allButFirst: end - 1) ]
]

{ #category : 'accessing' }
FEELRegex >> root [

	^ root
]

{ #category : 'initialization' }
FEELRegex >> setRoot: aNode groupCount: anInteger flags: aString [

	root := aNode.
	groupCount := anInteger.
	ignoresCase := aString includes: $i.
	isMultiline := aString includes: $m.
	dotMatchesAll := aString includes: $s
]

{ #category : 'matching' }
FEELRegex >> split: aString run: aFEELRun [
	"Answer the parts of the text between the matches."

	| end |
	self refuseEmptyMatch: aFEELRun.
	end := 1.
	^ Array streamContents: [ :parts |
			  (self matcherOn: aString run: aFEELRun) matchesDo: [ :start :next |
					  parts nextPut: (aString copyFrom: end to: start - 1).
					  end := next ].
			  parts nextPut: (aString allButFirst: end - 1) ]
]
