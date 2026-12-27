"
I read a text of FEEL and answer the FEELNode for it. I go down the grammar of the standard by hand, because where a name ends depends on the names in reach.

	(FEELParser on: '1 + 2') expression.
	(FEELParser on: '[1..10], > 20') unaryTests.
	(FEELParser on: 'net price * 2' names: (FEELNames types: { 'net price' -> FEELType number } asDictionary)) expression

Instance Variables
	source: a String
	position: the index of the next character
	names: the FEELNames in reach
	typeNames: a block that answers the type for a name, or nil
	depth: how many expressions are open. A very deep text is refused
	usesInput: whether the test that I read has a question mark in it
"
Class {
	#name : 'FEELParser',
	#superclass : 'Object',
	#instVars : [
		'source',
		'position',
		'names',
		'typeNames',
		'depth',
		'usesInput',
		'endsRange'
	],
	#category : 'DMN-FEEL-Parsing',
	#package : 'DMN-FEEL',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
FEELParser class >> keywords [
	"The words that end a name when nobody has declared it."

	^ #( 'and' 'or' 'if' 'then' 'else' 'for' 'return' 'in' 'some' 'every' 'satisfies' 'between' 'instance' 'function' 'external'
	     'true' 'false' 'null' )
]

{ #category : 'accessing' }
FEELParser class >> maximumDepth [
	"No person writes an expression with so many brackets inside of each other."

	^ 150
]

{ #category : 'instance creation' }
FEELParser class >> on: aString [

	^ self on: aString names: FEELNames none
]

{ #category : 'instance creation' }
FEELParser class >> on: aString names: aFEELNames [

	^ self new setSource: aString names: aFEELNames
]

{ #category : 'scanning' }
FEELParser >> accept: aString [
	"Skip the sign or the word when the text goes on with it."

	(self looksAt: aString) ifFalse: [ ^ false ].
	position := position + aString size.
	self skipSpace.
	^ true
]

{ #category : 'scanning' }
FEELParser >> acceptOperator: someOperators [
	"Skip and answer the first operator that the text goes on with, or answer nil."

	someOperators do: [ :each | (self accept: each) ifTrue: [ ^ each ] ].
	^ nil
]

{ #category : 'scanning' }
FEELParser >> atEnd [

	^ position > source size
]

{ #category : 'private' }
FEELParser >> comparison: anOperator with: aNode from: start [

	^ (self node: FEELComparisonTest from: start) setOperator: anOperator operand: aNode
]

{ #category : 'parsing tests' }
FEELParser >> endOfStringFrom: start [
	"Answer the index of the quote that ends the string."

	| index |
	index := start + 1.
	[ index <= source size and: [ (source at: index) ~= $" ] ] whileTrue: [
			index := index + ((source at: index) = $\
				          ifTrue: [ 2 ]
				          ifFalse: [ 1 ]) ].
	^ index
]

{ #category : 'private' }
FEELParser >> expect: aString [

	(self accept: aString) ifFalse: [ self fail: 'I expect ' , aString ]
]

{ #category : 'parsing ranges' }
FEELParser >> expectOpenEnd [

	((self accept: ')') or: [ self accept: '[' ]) ifFalse: [ self fail: 'I expect the end of the range' ]
]

{ #category : 'parsing' }
FEELParser >> expression [
	"Answer the node for the whole text."

	^ self whole: [ self parseExpression ]
]

{ #category : 'private' }
FEELParser >> fail: aString [

	^ FEELSyntaxError signal: aString source: source at: position
]

{ #category : 'parsing tests' }
FEELParser >> hasCommaInBrackets [
	"Look for a comma that belongs to the bracket at this place, and to no bracket inside of it. The brackets of ranges are not always in pairs, as in ]1..2] and (1..2]: a point stands for a bracket with two points after it."

	| index open previous |
	index := position.
	open := OrderedCollection new.
	[ index <= source size ] whileTrue: [
			| character |
			character := source at: index.
			character = $" ifTrue: [ index := self endOfStringFrom: index ].
			(character = $, and: [ open size = 1 ]) ifTrue: [ ^ true ].
			(character = $. and: [ previous = $. ]) ifTrue: [ open at: open size put: $. ].
			(self
				 isBracket: character
				 openingAt: index
				 in: open
				 after: previous)
				ifTrue: [ open add: character ]
				ifFalse: [
						('()[]{}' includes: character) ifTrue: [
								open removeLast.
								open ifEmpty: [ ^ false ] ] ].
			(FEELNames isSpace: character) ifFalse: [ previous := character ].
			index := index + 1 ].
	^ false
]

{ #category : 'parsing tests' }
FEELParser >> isBracket: aCharacter openingAt: anInteger in: openBrackets after: anotherCharacter [

	| next |
	('({' includes: aCharacter) ifTrue: [ ^ true ].
	aCharacter = $] ifTrue: [
			^ anotherCharacter = $, or: [
				  ('({' includes: openBrackets last) or: [ anotherCharacter = $[ and: [ self isConstantAfter: anInteger ] ] ] ].
	aCharacter = $[ ifFalse: [ ^ false ].
	(openBrackets isEmpty or: [ openBrackets last ~= $. ]) ifTrue: [ ^ true ].
	next := (anInteger + 1 to: source size) detect: [ :index | (FEELNames isSpace: (source at: index)) not ] ifNone: [ ^ false ].
	^ (')],}' includes: (source at: next)) not
]

{ #category : 'parsing ranges' }
FEELParser >> isConstantAfter: anInteger [
	"Say whether a number, a string or a date comes after the bracket at this place. In []1..2], 3] the second bracket starts a range then, and does not end an empty list."

	| next |
	next := (anInteger + 1 to: source size) detect: [ :index | (FEELNames isSpace: (source at: index)) not ] ifNone: [ ^ false ].
	^ (source at: next) isDigit or: [ '"@' includes: (source at: next) ]
]

{ #category : 'parsing values' }
FEELParser >> isEndOfRange [
	"In [1..10[ the last bracket ends the range, and starts no filter. Look at what comes after it."

	| start next isEnd |
	start := position.
	self accept: '['.
	next := self peek.
	isEnd := self atEnd or: [ (')],}' includes: next) or: [ next = $. and: [ (self peekAt: 1) isDigit not ] ] ].
	position := start.
	isEnd ifTrue: [ ^ true ].
	self accept: '['.
	isEnd := #( 'and' 'or' 'then' 'else' 'return' 'satisfies' ) anySatisfy: [ :each | self looksAt: each ].
	position := start.
	^ isEnd
]

{ #category : 'scanning' }
FEELParser >> isNumberAt: anInteger [
	"Say whether a number without a sign starts so many characters after this place."

	| character |
	character := self peekAt: anInteger.
	^ (character between: $0 and: $9) or: [ character = $. and: [ (self peekAt: anInteger + 1) between: $0 and: $9 ] ]
]

{ #category : 'scanning' }
FEELParser >> looksAt: aString [
	"Say whether the text goes on with a sign or a word. A word must end where the text ends it."

	aString doWithIndex: [ :each :index | (self peekAt: index - 1) = each ifFalse: [ ^ false ] ].
	^ (FEELNames isPart: aString last) not or: [ (FEELNames isPart: (self peekAt: aString size)) not ]
]

{ #category : 'private' }
FEELParser >> nested: aBlock [
	"A text with very many brackets must not fill the memory."

	| result |
	depth := depth + 1.
	depth > self class maximumDepth ifTrue: [ self fail: 'The expression has too many parts inside of each other' ].
	result := aBlock value.
	depth := depth - 1.
	^ result
]

{ #category : 'private' }
FEELParser >> node: aClass from: start [
	"The node ends at the last character that was read."

	| stop |
	stop := position - 1.
	[ stop > start and: [ FEELNames isSpace: (source at: stop) ] ] whileTrue: [ stop := stop - 1 ].
	^ aClass new
		  setSource: source from: start to: stop;
		  yourself
]

{ #category : 'parsing operators' }
FEELParser >> parseAdditive [

	^ self parseBinary: #( '+' '-' ) as: FEELArithmeticNode operand: [ self parseMultiplicative ]
]

{ #category : 'parsing operators' }
FEELParser >> parseBetween: aNode from: start [

	| low high |
	low := self parseAdditive.
	self expect: 'and'.
	high := self parseAdditive.
	^ (self node: FEELBetweenNode from: start) setOperand: aNode low: low high: high
]

{ #category : 'parsing operators' }
FEELParser >> parseBinary: someOperators as: aClass operand: aBlock [
	"Operators of one level group from the left."

	| start left operator |
	start := position.
	left := aBlock value.
	[ (operator := self acceptOperator: someOperators) isNotNil ] whileTrue: [
			| right |
			right := aBlock value.
			left := (self node: aClass from: start) setOperator: operator left: left right: right ].
	^ left
]

{ #category : 'parsing values' }
FEELParser >> parseBrackets [
	"An open bracket starts a range such as (1..10], or it groups an expression. A comparison in it, such as (< 10), is a range too."

	| start expression |
	start := position.
	self expect: '('.
	expression := self nested: [ self parseComparisonTest ].
	expression ifNil: [
			expression := self parseExpression.
			(self accept: '..') ifTrue: [ ^ self parseRangeFrom: start first: expression included: false ] ].
	self expect: ')'.
	^ expression
]

{ #category : 'parsing values' }
FEELParser >> parseCallAfter: aNode from: start [

	| arguments argumentNames name |
	arguments := OrderedCollection new.
	argumentNames := OrderedCollection new.
	(self accept: ')') ifFalse: [
			[
				(name := self scanKey) ifNotNil: [ argumentNames add: name ].
				arguments add: (self parseComparisonTest ifNil: [ self parseExpression ]).
				self accept: ',' ] whileTrue.
			self expect: ')' ].
	(argumentNames isEmpty or: [ argumentNames size = arguments size and: [ argumentNames asSet size = arguments size ] ]) ifFalse: [
		self fail: 'Either all arguments have a name of their own, or none' ].
	^ (self node: FEELInvocationNode from: start)
		  setFunction: aNode
		  arguments: arguments asArray
		  names: (argumentNames isEmpty ifFalse: [ argumentNames asArray ])
]

{ #category : 'parsing operators' }
FEELParser >> parseComparison [

	| start left operator |
	start := position.
	left := self parseAdditive.
	[ (operator := self acceptOperator: #( '=' '!=' '<=' '<' '>=' '>' 'between' 'in' )) isNotNil ] whileTrue: [
			left := operator = 'between'
				        ifTrue: [ self parseBetween: left from: start ]
				        ifFalse: [
						        operator = 'in'
							        ifTrue: [ self parseMembership: left from: start ]
							        ifFalse: [
									        | right |
									        right := self parseAdditive.
									        (self node: FEELComparisonNode from: start) setOperator: operator left: left right: right ] ] ].
	^ left
]

{ #category : 'parsing tests' }
FEELParser >> parseComparisonTest [
	"Read a test such as < 10, or answer nil."

	| start operator |
	start := position.
	operator := (self acceptOperator: #( '<=' '<' '>=' '>' '!=' '=' )) ifNil: [ ^ nil ].
	^ self comparison: operator with: self parseAdditive from: start
]

{ #category : 'parsing operators' }
FEELParser >> parseConjunction [

	^ self parseBinary: #( 'and' ) as: FEELLogicNode operand: [ self parseComparison ]
]

{ #category : 'parsing values' }
FEELParser >> parseContext [

	| start entries known |
	start := position.
	self expect: '{'.
	entries := OrderedCollection new.
	known := names inner: Dictionary new.
	(self accept: '}') ifFalse: [
			[
				| name value |
				name := self parseKey.
				(entries anySatisfy: [ :each | each key = name ]) ifTrue: [ self fail: 'The context has two entries ' , name ].
				self withNames: known do: [ value := self parseExpression ].
				entries add: name -> value.
				known at: name put: value staticType.
				self accept: ',' ] whileTrue.
			self expect: '}' ].
	^ (self node: FEELContextNode from: start) setEntries: entries asArray
]

{ #category : 'parsing types' }
FEELParser >> parseContextType [

	| members |
	members := OrderedCollection new.
	[
		members add: (self scanKey ifNil: [ self fail: 'I expect the name of a member' ]) -> self parseType.
		self accept: ',' ] whileTrue.
	self expect: '>'.
	^ FEELType contextOf: members
]

{ #category : 'parsing operators' }
FEELParser >> parseDisjunction [

	^ self parseBinary: #( 'or' ) as: FEELLogicNode operand: [ self parseConjunction ]
]

{ #category : 'parsing values' }
FEELParser >> parseElement [

	^ self parseComparisonTest ifNil: [ self parseExpression ]
]

{ #category : 'parsing ranges' }
FEELParser >> parseEndOfRange [
	"Read the second value of a range. A [ after it can close the range."

	^ self parseExpressionBeforeEndOfRange: true
]

{ #category : 'parsing operators' }
FEELParser >> parseExpression [

	^ self parseExpressionBeforeEndOfRange: false
]

{ #category : 'parsing ranges' }
FEELParser >> parseExpressionBeforeEndOfRange: aBoolean [

	| outer expression |
	outer := endsRange.
	endsRange := aBoolean.
	expression := self nested: [ self parseDisjunction ].
	endsRange := outer.
	^ expression
]

{ #category : 'parsing values' }
FEELParser >> parseFilterAfter: aNode from: start [

	| condition |
	self expect: '['.
	self withNames: (names forElementsOf: aNode staticType) do: [ condition := self parseExpression ].
	self expect: ']'.
	^ (self node: FEELFilterNode from: start) setTarget: aNode condition: condition
]

{ #category : 'parsing values' }
FEELParser >> parseFor [

	^ self parseIteration: 'for' body: 'return' as: FEELForNode
]

{ #category : 'parsing values' }
FEELParser >> parseFunction [

	| start parameters types body |
	start := position.
	self expect: 'function'.
	self expect: '('.
	parameters := OrderedCollection new.
	types := OrderedCollection new.
	(self accept: ')') ifFalse: [
			[
				self parseParameterInto: parameters types: types.
				self accept: ',' ] whileTrue.
			self expect: ')' ].
	(self accept: 'external')
		ifTrue: [ self parseExpression ]
		ifFalse: [
		self withNames: (names inner: (Dictionary newFromKeys: parameters andValues: types)) do: [ body := self parseExpression ] ].
	^ (self node: FEELFunctionNode from: start) setParameters: parameters asArray types: types asArray body: body
]

{ #category : 'parsing types' }
FEELParser >> parseFunctionType [

	| types |
	types := OrderedCollection new.
	(self accept: '>') ifFalse: [
			[
				types add: self parseType.
				self accept: ',' ] whileTrue.
			self expect: '>' ].
	self expect: '->'.
	^ FEELType functionFrom: types to: self parseType
]

{ #category : 'parsing values' }
FEELParser >> parseIf [

	| start condition consequence alternative |
	start := position.
	self expect: 'if'.
	condition := self parseExpression.
	self expect: 'then'.
	consequence := self parseExpression.
	self expect: 'else'.
	alternative := self parseExpression.
	^ (self node: FEELIfNode from: start) setCondition: condition then: consequence else: alternative
]

{ #category : 'parsing values' }
FEELParser >> parseInput [
	"The question mark is the value that a cell tests."

	| start |
	start := position.
	(names typeOf: '?') ifNil: [ self fail: 'There is no tested value here' ].
	self expect: '?'.
	usesInput := true.
	^ (self node: FEELVariable from: start) setName: '?' type: (names typeOf: '?')
]

{ #category : 'parsing values' }
FEELParser >> parseIteration: firstWord body: secondWord as: aClass [
	"Each iterator sees the names of the ones before it."

	| start iterators body known |
	start := position.
	self expect: firstWord.
	iterators := OrderedCollection new.
	known := names with: 'partial' type: FEELType list.
	[
		self withNames: known do: [ iterators add: self parseIterator ].
		known := known with: iterators last name type: iterators last staticType.
		self accept: ',' ] whileTrue.
	self expect: secondWord.
	self withNames: known do: [ body := self parseExpression ].
	^ (self node: aClass from: start) setIterators: iterators asArray body: body
]

{ #category : 'parsing values' }
FEELParser >> parseIterator [

	| start name domain last |
	start := position.
	name := self scanNameBefore: 'in'.
	domain := self parseExpression.
	(self accept: '..') ifTrue: [ last := self parseExpression ].
	^ (self node: FEELIterator from: start) setName: name domain: domain last: last
]

{ #category : 'parsing values' }
FEELParser >> parseKey [

	| name |
	self peek = $" ifFalse: [ ^ self scanKey ifNil: [ self fail: 'I expect the name of an entry' ] ].
	name := self scanString.
	self expect: ':'.
	^ name
]

{ #category : 'parsing values' }
FEELParser >> parseKeyword: aWord [
	"Read what the keyword starts. Answer nil for another word."

	aWord = 'if' ifTrue: [ ^ self parseIf ].
	aWord = 'for' ifTrue: [ ^ self parseFor ].
	aWord = 'some' ifTrue: [ ^ self parseQuantified: false ].
	aWord = 'every' ifTrue: [ ^ self parseQuantified: true ].
	aWord = 'function' ifTrue: [ ^ self parseFunction ].
	#( 'true' 'false' 'null' ) with: { true. false. nil } do: [ :word :value |
			aWord = word ifTrue: [
					| start |
					start := position.
					self accept: word.
					^ (self node: FEELLiteral from: start) setValue: value ] ].
	(self class keywords includes: aWord) ifTrue: [
		self fail: (String streamContents: [ :stream | stream << 'The word ' << aWord << ' does not belong here' ]) ].
	^ nil
]

{ #category : 'parsing values' }
FEELParser >> parseList [
	"Read a list, or a range such as [1..10]."

	| start elements |
	start := position.
	self expect: '['.
	elements := OrderedCollection new.
	((self isConstantAfter: position) not and: [ self accept: ']' ]) ifFalse: [
			elements add: self parseElement.
			(self accept: '..') ifTrue: [ ^ self parseRangeFrom: start first: elements first included: true ].
			[ self accept: ',' ] whileTrue: [ elements add: self parseElement ].
			self expect: ']' ].
	^ (self node: FEELListNode from: start) setElements: elements asArray
]

{ #category : 'parsing operators' }
FEELParser >> parseMembership: aNode from: start [

	| tests |
	tests := self parseTestList ifNil: [ { (self test: [ self parseComparisonTest ifNil: [ self parseAdditive ] ]) } ].
	^ (self node: FEELMembershipNode from: start) setOperand: aNode tests: tests
]

{ #category : 'parsing operators' }
FEELParser >> parseMultiplicative [

	| start left operator |
	start := position.
	left := self parsePower.
	[ (self looksAt: '**') not and: [ (operator := self acceptOperator: #( '*' '/' )) isNotNil ] ] whileTrue: [
			| right |
			right := self parsePower.
			left := (self node: FEELArithmeticNode from: start) setOperator: operator left: left right: right ].
	^ left
]

{ #category : 'parsing tests' }
FEELParser >> parseNegatedTests [
	"Read not( ... ) when it is the whole cell, or answer nil. Otherwise not is the function."

	| start tests |
	start := position.
	(self accept: 'not') ifTrue: [
			(self accept: '(') ifTrue: [
					tests := self parseTests.
					((self accept: ')') and: [ self atEnd ]) ifTrue: [ ^ tests ] ] ].
	position := start.
	usesInput := false.
	^ nil
]

{ #category : 'parsing values' }
FEELParser >> parseNumber [

	| start number |
	start := position.
	self peek = $- ifTrue: [ position := position + 1 ].
	self scanDigits.
	(self peek = $. and: [ (self peekAt: 1) between: $0 and: $9 ]) ifTrue: [
			position := position + 1.
			self scanDigits ].
	self scanExponent.
	(FEELNames isPart: self peek) ifTrue: [ self fail: 'A letter does not belong to the number' ].
	position - start > 10000 ifTrue: [ self fail: 'The number is too long' ].
	number := [ 0 asDecimal + (Decimal fromString: (source copyFrom: start to: position - 1)) ]
		          on: DecimalError
		          do: [ self fail: 'The number is too large' ].
	self skipSpace.
	^ (self node: FEELLiteral from: start) setValue: number
]

{ #category : 'parsing values' }
FEELParser >> parseOpenRange [
	"Read a range such as ]1..10]."

	| start first |
	start := position.
	self expect: ']'.
	first := self parseExpression.
	self expect: '..'.
	^ self parseRangeFrom: start first: first included: false
]

{ #category : 'parsing values' }
FEELParser >> parseParameterInto: parameters types: types [

	| name |
	name := self scanKey.
	name
		ifNil: [
				name := self scanWords.
				name isEmpty ifTrue: [ self fail: 'I expect the name of a parameter' ].
				types add: FEELType any ]
		ifNotNil: [ types add: self parseType ].
	(parameters includes: name) ifTrue: [ self fail: 'The function has two parameters ' , name ].
	parameters add: name
]

{ #category : 'parsing values' }
FEELParser >> parsePathAfter: aNode from: start [

	| members name |
	members := FEELNames new setTypes: (self typesOfMembers: aNode staticType) parent: nil.
	name := (self scanKnownNameIn: members) ifNil: [ self scanWords ].
	name isEmpty ifTrue: [ self fail: 'I expect a name after the point' ].
	^ (self node: FEELPathNode from: start) setTarget: aNode name: name
]

{ #category : 'parsing values' }
FEELParser >> parsePostfix [
	"Read a value, then the paths, filters and calls after it."

	| start node |
	start := position.
	node := self parsePrimary.
	[ true ] whileTrue: [
			| next |
			next := self parseStepAfter: node from: start.
			next ifNil: [ ^ node ].
			node := next ]
]

{ #category : 'parsing operators' }
FEELParser >> parsePower [

	^ self parseBinary: #( '**' ) as: FEELArithmeticNode operand: [ self parseUnary ]
]

{ #category : 'parsing values' }
FEELParser >> parsePrimary [

	| start character |
	start := position.
	self atEnd ifTrue: [ self fail: 'The expression ends too early' ].
	character := self peek.
	((self isNumberAt: 0) or: [ character = $- and: [ self isNumberAt: 1 ] ]) ifTrue: [ ^ self parseNumber ].
	character = $" ifTrue: [
			| string |
			string := self scanString.
			^ (self node: FEELLiteral from: start) setValue: string ].
	character = $@ ifTrue: [ ^ self parseTemporal ].
	character = $( ifTrue: [ ^ self parseBrackets ].
	character = $[ ifTrue: [ ^ self parseList ].
	character = $] ifTrue: [ ^ self parseOpenRange ].
	character = ${ ifTrue: [ ^ self parseContext ].
	character = $? ifTrue: [ ^ self parseInput ].
	^ self parseWord
]

{ #category : 'parsing values' }
FEELParser >> parseQuantified: isEvery [

	^ (self
		   parseIteration: (isEvery
				    ifTrue: [ 'every' ]
				    ifFalse: [ 'some' ])
		   body: 'satisfies'
		   as: FEELQuantifiedNode) setIsEvery: isEvery
]

{ #category : 'parsing values' }
FEELParser >> parseRangeFrom: start first: aNode included: aBoolean [

	| last lastIncluded |
	last := self parseEndOfRange.
	lastIncluded := self accept: ']'.
	lastIncluded ifFalse: [ self expectOpenEnd ].
	^ (self node: FEELRangeNode from: start)
		  setFirst: aNode
		  included: aBoolean
		  last: last
		  included: lastIncluded
]

{ #category : 'parsing ranges' }
FEELParser >> parseRangeWithoutEnd [
	"Read a range such as [2..), or answer nil."

	| start operator operand |
	start := position.
	operator := (self accept: '[')
		            ifTrue: [ '>=' ]
		            ifFalse: [ ((self accept: '(') or: [ self accept: ']' ]) ifTrue: [ '>' ] ].
	operator ifNil: [ ^ nil ].
	operand := self atEnd ifFalse: [ self parseExpression ].
	((self accept: '..') and: [ (self accept: ')') or: [ self accept: '[' ] ]) ifFalse: [
			position := start.
			^ nil ].
	^ self comparison: operator with: operand from: start
]

{ #category : 'parsing ranges' }
FEELParser >> parseRangeWithoutStart [
	"Read a range such as (..2], or answer nil."

	| start operand |
	start := position.
	(((self accept: '(') or: [ self accept: ']' ]) and: [ self accept: '..' ]) ifFalse: [
			position := start.
			^ nil ].
	operand := self parseEndOfRange.
	^ self
		  comparison: ((self accept: ']')
				   ifTrue: [ '<=' ]
				   ifFalse: [
						   self expectOpenEnd.
						   '<' ])
		  with: operand
		  from: start
]

{ #category : 'parsing values' }
FEELParser >> parseStepAfter: aNode from: start [

	(self looksAt: '..') ifTrue: [ ^ nil ].
	(self accept: '.') ifTrue: [ ^ self parsePathAfter: aNode from: start ].
	(self peek = $[ and: [ (endsRange and: [ self isEndOfRange ]) not ]) ifTrue: [ ^ self parseFilterAfter: aNode from: start ].
	(self accept: '(') ifTrue: [ ^ self parseCallAfter: aNode from: start ].
	(self accept: 'instance') ifTrue: [
			| type |
			self expect: 'of'.
			type := self parseType.
			^ (self node: FEELInstanceOfNode from: start) setOperand: aNode type: type ].
	^ nil
]

{ #category : 'parsing values' }
FEELParser >> parseTemporal [

	| start value |
	start := position.
	self expect: '@'.
	self peek = $" ifFalse: [ self fail: 'I expect a string after @' ].
	value := [ (FEELTemporalReader on: self scanString) any ]
		         on: FEELFailure
		         do: [ :failure | self fail: failure messageText ].
	^ (self node: FEELLiteral from: start) setValue: value
]

{ #category : 'parsing tests' }
FEELParser >> parseTestList [
	"After the word in, brackets may hold several tests. Answer nil when they hold one expression, because an operator may follow, as in (1 + 2) * 3."

	| start tests |
	(self peek = $( and: [ self hasCommaInBrackets ]) ifFalse: [ ^ nil ].
	start := position.
	self expect: '('.
	tests := self parseTests.
	self expect: ')'.
	tests size > 1 ifTrue: [ ^ tests ].
	"The comma was that of a loop, as in (for x in a, y in b return x * y)."
	position := start.
	^ nil
]

{ #category : 'parsing tests' }
FEELParser >> parseTests [

	| tests |
	tests := OrderedCollection new.
	[
		tests add: (self test: [ self parseComparisonTest ifNil: [ self parseExpression ] ]).
		self accept: ',' ] whileTrue.
	^ tests asArray
]

{ #category : 'parsing types' }
FEELParser >> parseType [

	^ self nested: [ self parseTypeWithParts ifNil: [ self parseTypeName ] ]
]

{ #category : 'parsing types' }
FEELParser >> parseTypeName [

	| start name |
	start := position.
	FEELType names do: [ :each |
			(FEELNames endOf: each in: source at: position) ifNotNil: [ :end |
					position := end + 1.
					self skipSpace.
					(self typeNamed: each) ifNotNil: [ :type | ^ type ] ] ].
	position := start.
	name := String streamContents: [ :stream |
			        stream nextPutAll: self scanWords.
			        [ (self looksAt: '..') not and: [ self accept: '.' ] ] whileTrue: [
					        stream nextPut: $..
					        stream nextPutAll: self scanWords ] ].
	^ (self typeNamed: name) ifNil: [
			  position := start.
			  self fail: 'There is no type ' , name ]
]

{ #category : 'parsing types' }
FEELParser >> parseTypeWithParts [
	"Read a type such as list<number>, or answer nil."

	| start word type |
	start := position.
	word := self scanWord.
	self skipSpace.
	((#( 'list' 'range' 'context' 'function' ) includes: word) and: [ self accept: '<' ]) ifFalse: [
			position := start.
			^ nil ].
	word = 'function' ifTrue: [ ^ self parseFunctionType ].
	word = 'context' ifTrue: [ ^ self parseContextType ].
	type := self parseType.
	self expect: '>'.
	^ word = 'list'
		  ifTrue: [ FEELType listOf: type ]
		  ifFalse: [ FEELType rangeOf: type ]
]

{ #category : 'parsing operators' }
FEELParser >> parseUnary [
	"The sign in front of a digit belongs to the number."

	| start operand |
	start := position.
	(self peek = $- and: [ self isNumberAt: 1 ]) ifTrue: [ ^ self parsePostfix ].
	(self accept: '-') ifFalse: [ ^ self parsePostfix ].
	operand := self nested: [ self parseUnary ].
	^ (self node: FEELNegationNode from: start) setOperand: operand
]

{ #category : 'parsing tests' }
FEELParser >> parseUnaryTests [

	| start tests |
	start := position.
	self skipDash ifTrue: [ ^ (self node: FEELUnaryTests from: start) setTests: nil isNegated: false ].
	tests := self parseNegatedTests.
	tests ifNotNil: [ ^ (self node: FEELUnaryTests from: start) setTests: tests isNegated: true ].
	tests := self parseTests.
	^ (self node: FEELUnaryTests from: start) setTests: tests isNegated: false
]

{ #category : 'parsing values' }
FEELParser >> parseWord [

	| start known word |
	start := position.
	known := self scanKnownNameIn: names.
	word := known ifNil: [ self scanWord ].
	(known isNil or: [ self class keywords includes: known ]) ifTrue: [
			position := start.
			(self parseKeyword: word) ifNotNil: [ :node | ^ node ].
			word := self scanWords ].
	word isEmpty ifTrue: [ self fail: 'I expect a value' ].
	^ (self node: FEELVariable from: start) setName: word type: ((names typeOf: word) ifNil: [ FEELType any ])
]

{ #category : 'scanning' }
FEELParser >> peek [
	"Answer the next character, or a character that stands in no expression at the end."

	^ self peekAt: 0
]

{ #category : 'scanning' }
FEELParser >> peekAt: offset [

	^ source at: position + offset ifAbsent: [ Character null ]
]

{ #category : 'accessing' }
FEELParser >> rangeLiteral [
	"Answer the node for a text that holds one range. Only here may an end be left out, as in [2..) and (..2]."

	^ self whole: [ self parseRangeWithoutStart ifNil: [ self parseRangeWithoutEnd ifNil: [ self parseExpression ] ] ]
]

{ #category : 'scanning' }
FEELParser >> scanDigits [

	| start |
	start := position.
	[ self peek between: $0 and: $9 ] whileTrue: [ position := position + 1 ].
	^ source copyFrom: start to: position - 1
]

{ #category : 'parsing values' }
FEELParser >> scanEscapeOn: aStream [
	"A sign after a backslash that has no meaning of its own stays with the backslash, as patterns need it."

	| letter index code |
	letter := self peekAt: 1.
	position := position + 2.
	letter = $u ifTrue: [
			code := self scanHexadecimal: 4.
			((code between: 16rD800 and: 16rDBFF) and: [ (self looksAt: '\') and: [ (self peekAt: 1) = $u ] ]) ifTrue: [
					position := position + 2.
					code := code - 16rD800 * 1024 + (self scanHexadecimal: 4) - 16rDC00 + 16r10000 ].
			^ self write: code on: aStream ].
	letter = $U ifTrue: [ ^ self write: (self scanHexadecimal: 6) on: aStream ].
	index := 'ntr"\''' indexOf: letter.
	index = 0 ifTrue: [
			aStream nextPut: $\.
			position := position - 1.
			^ self ].
	aStream nextPut: ({
			 Character lf.
			 Character tab.
			 Character cr.
			 $".
			 $\.
			 $' } at: index)
]

{ #category : 'parsing values' }
FEELParser >> scanExponent [

	| offset |
	(self peek = $e or: [ self peek = $E ]) ifFalse: [ ^ self ].
	offset := ((self peekAt: 1) = $- or: [ (self peekAt: 1) = $+ ])
		          ifTrue: [ 2 ]
		          ifFalse: [ 1 ].
	((self peekAt: offset) between: $0 and: $9) ifFalse: [ ^ self ].
	position := position + offset.
	self scanDigits size > 9 ifTrue: [ self fail: 'The number is too large' ]
]

{ #category : 'parsing values' }
FEELParser >> scanHexadecimal: size [

	| value |
	value := 0.
	size timesRepeat: [
			| digit |
			digit := '0123456789abcdef' indexOf: self peek asLowercase.
			digit = 0 ifTrue: [ self fail: 'I expect a hexadecimal digit' ].
			value := value * 16 + digit - 1.
			position := position + 1 ].
	^ value
]

{ #category : 'scanning' }
FEELParser >> scanKey [
	"Read a name up to the colon after it, or answer nil. The name of a parameter or of an entry may hold signs."

	| start name |
	start := position.
	(FEELNames isStart: self peek) ifTrue: [
			[
			(FEELNames isPart: self peek) or: [
				self atEnd not and: [ (FEELNames isSpace: self peek) or: [ './-''+*' includes: self peek ] ] ] ] whileTrue: [
				position := position + 1 ].
			self peek = $: ifTrue: [
					name := FEELNames normalize: (source copyFrom: start to: position - 1).
					self accept: ':'.
					^ name ] ].
	position := start.
	^ nil
]

{ #category : 'scanning' }
FEELParser >> scanKnownNameIn: aFEELNames [
	"Skip and answer the longest declared name at this place, or answer nil."

	| name words start |
	self atEnd ifTrue: [ ^ nil ].
	start := position.
	name := (aFEELNames longestIn: source at: position) ifNil: [ ^ nil ].
	position := (FEELNames endOf: name in: source at: start) + 1.
	self skipSpace.
	(FEELNames isStart: self peek) ifFalse: [ ^ name ].
	position := start.
	words := self scanWords.
	words size > name size ifTrue: [ ^ words ].
	position := (FEELNames endOf: name in: source at: start) + 1.
	self skipSpace.
	^ name
]

{ #category : 'parsing values' }
FEELParser >> scanNameBefore: aWord [

	| name |
	name := self scanWords.
	(name isEmpty or: [ self class keywords includes: name ]) ifTrue: [ self fail: 'I expect a name' ].
	self expect: aWord.
	^ name
]

{ #category : 'parsing values' }
FEELParser >> scanString [

	| result |
	position := position + 1.
	result := String streamContents: [ :stream |
			          [
				          self atEnd ifTrue: [ self fail: 'The string has no end' ].
				          self peek = $" ] whileFalse: [
					          self peek = $\
						          ifTrue: [ self scanEscapeOn: stream ]
						          ifFalse: [
								          stream nextPut: self peek.
								          position := position + 1 ] ] ].
	position := position + 1.
	self skipSpace.
	^ result
]

{ #category : 'scanning' }
FEELParser >> scanWord [
	"Answer the next word, or an empty text."

	| start |
	start := position.
	(FEELNames isStart: self peek) ifFalse: [ ^ '' ].
	[ FEELNames isPart: self peek ] whileTrue: [ position := position + 1 ].
	^ source copyFrom: start to: position - 1
]

{ #category : 'scanning' }
FEELParser >> scanWords [
	"Answer the words up to a keyword or a sign, as one name. This is the best guess for a name that nobody has declared."

	| words before |
	words := OrderedCollection new.
	[
		before := position.
		(words isNotEmpty and: [ self peek isDigit ])
			ifTrue: [ words add: self scanDigits ]
			ifFalse: [ words add: self scanWord ].
		words last isEmpty or: [ (self class keywords includes: words last) and: [ words size > 1 ] ] ] whileFalse: [ self skipSpace ].
	position := before.
	^ ' ' join: words allButLast
]

{ #category : 'initialization' }
FEELParser >> setSource: aString names: aFEELNames [

	source := aString.
	names := aFEELNames.
	position := 1.
	depth := 0.
	endsRange := false.
	usesInput := false
]

{ #category : 'scanning' }
FEELParser >> skipComment [

	| end |
	self peek = $/ ifFalse: [ ^ false ].
	(self peekAt: 1) = $/ ifTrue: [
			[ self atEnd or: [ self peek = Character cr or: [ self peek = Character lf ] ] ] whileFalse: [ position := position + 1 ].
			^ true ].
	(self peekAt: 1) = $* ifFalse: [ ^ false ].
	end := source indexOfSubCollection: '*/' startingAt: position + 2 ifAbsent: [ self fail: 'The comment has no end' ].
	position := end + 2.
	^ true
]

{ #category : 'parsing tests' }
FEELParser >> skipDash [
	"A cell with only a - takes every value."

	| start |
	start := position.
	((self accept: '-') and: [ self atEnd ]) ifTrue: [ ^ true ].
	position := start.
	^ false
]

{ #category : 'scanning' }
FEELParser >> skipSpace [
	"Skip white space and comments."

	[ self atEnd ] whileFalse: [
			(FEELNames isSpace: self peek)
				ifTrue: [ position := position + 1 ]
				ifFalse: [ self skipComment ifFalse: [ ^ self ] ] ]
]

{ #category : 'parsing tests' }
FEELParser >> test: aBlock [
	"The block reads one test. Notice whether it uses the tested value."

	| start outer expression inner |
	start := position.
	outer := usesInput.
	usesInput := false.
	expression := aBlock value.
	inner := usesInput.
	usesInput := outer or: [ inner ].
	^ (self node: FEELTest from: start) setExpression: expression usesInput: inner
]

{ #category : 'parsing' }
FEELParser >> type [
	"Answer the type that the whole text names."

	^ self whole: [ self parseType ]
]

{ #category : 'parsing types' }
FEELParser >> typeNamed: aName [

	^ (typeNames ifNotNil: [ typeNames value: aName ]) ifNil: [ FEELType named: aName ]
]

{ #category : 'accessing' }
FEELParser >> typeNames: aBlock [
	"The block answers the type for a name of the model, or nil."

	typeNames := aBlock
]

{ #category : 'parsing values' }
FEELParser >> typesOfMembers: aType [

	| types |
	types := Dictionary new.
	aType memberNames do: [ :each | types at: each put: (aType memberTypeAt: each) ].
	^ types
]

{ #category : 'parsing' }
FEELParser >> unaryTests [
	"Answer the node for the whole text, as a cell of a decision table. The names may give a type to the tested value, whose name is ?."

	(names typeOf: '?') ifNil: [ names := names with: '?' type: FEELType any ].
	^ self whole: [ self parseUnaryTests ]
]

{ #category : 'private' }
FEELParser >> whole: aBlock [

	| result |
	self skipSpace.
	result := aBlock value.
	self skipSpace.
	self atEnd ifFalse: [ self fail: 'This does not belong to the expression' ].
	^ result
]

{ #category : 'private' }
FEELParser >> withNames: aFEELNames do: aBlock [

	| outer result |
	outer := names.
	names := aFEELNames.
	result := aBlock value.
	names := outer.
	^ result
]

{ #category : 'parsing values' }
FEELParser >> write: code on: aStream [

	code > 16r10FFFF ifTrue: [ self fail: 'There is no such character' ].
	aStream nextPut: (Character value: code)
]
