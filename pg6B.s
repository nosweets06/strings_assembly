.file "pg6B.s" # file name

.section .rodata # read-only section

string1:
.string "I'm big fan of small word. No like big word or good grammar. Grammar too hard."

string2:
.string "I really hate how nice the weather is getting."

string3:
.string "What"

string4:
.string "Amazing, isn't it? With just the slightest touch the material warps around the skin effortlessly."

string5:
.string "Jensen tripled his partner count in just one week!"

pri:
.string "%s\n"

sortPri:
.string "%s\n"

# PART 2

wordPri:
.string "Words %ld: %s\n"

# PART 3

singlePri:
.string "%s || size: %ld| alignment: %ld| padding %ld\n"

totalPri:
.string "Total || size: %ld| alignment: %ld\n"

.data # write data section

checkS:
	.quad 1 # can change to 1 to call all strings func.
checkW:
	.quad 1 # same as above switch to 1 call all words func.

.align 8 # align to 8 bits boundary

.text # main source code

.globl main
	.type main, @function

main: 
	pushq %rbp # stack base
	movq %rsp, %rbp # stack ptr.
	
	# check if rdi
	cmpq $1, %rdi
	jg goToInfomation

	# ADDING STRING FORMAT
	# To add more strings:
	# Add string to .rodata section
	# Create more/ less room on the stack by 8 bytes (rsp)
	# if adding more strings, add movq to store the ptr.
	# lastly update rsi

	subq $40, %rsp # room for string on the stack

	# strings in stack
	movq $string5, -8(%rbp)
	movq $string4, -16(%rbp)
	movq $string3, -24(%rbp)
	movq $string2, -32(%rbp)
	movq $string1, -40(%rbp)
	
	leaq -40(%rbp), %rdi # address of string[1] in rdi
	movq $5, %rsi # num. of str.
	
	cmpq $0, checkS # chk. if printing all str.
	jne goToAllStr 
	
	leaq -40(%rbp), %rdi
	movq $5, %rsi
	call shortString # find shortest str.
	
	jmp checkWords # go to next func chk.

goToAllStr:
	
	call sortStrings # sort str.
	
	leaq -40(%rbp), %rdi
	movq $5, %rsi
	movq $0, %rdx # 0 for printing strings
	call printAll # printin str. in order

checkWords:

	leaq -40(%rbp), %rdi
	movq $5, %rsi

	cmpq $0, checkW # chk. if print all words.
	jne goToAllWord
	
	call shortWord # find shortest word
	jmp mainEnd

goToAllWord:
	
	call sortWords # sort by word

	leaq -40(%rbp), %rdi
	movq $5, %rsi
	movq $1, %rdx # 1 for putting words
	call printAll # print all words

	jmp mainEnd

goToInfomation:

	call infomation
	jmp mainEnd

mainEnd:

	leave
	ret

.size main, .-main

# Func. to find shortest string from arr. of str. ptr. with ptr. saved
# on the stack, and given the num. of str.
# rdi = ptr. to str
# rsi = num. of str.
.globl shortString
	.type shortString, @function

shortString:

	pushq %rbp
	movq %rsp, %rbp

	# Callee-Saved
	pushq %rbx # counter
	pushq %rbp # num. of str.
	pushq %r12 # ptr at base
	pushq %r13 # least string
	pushq %r14 # least length at string

	# assume 1st string is least
	movq %rdi, %r12 # save address in r12
		movq (%r12), %r13 # def. for value in r13
		movq %r13, %rdi # string value in rdi
	call strlen
	movq %rax, %r14 # length in 14

	movq %rsi, %rbp # save num. of str. in rbp
	movq $1, %rbx # counter at 1

shortLoop:

	cmpq %rbp, %rbx # chk if counter is less than 5
	jge shortDone
	
	movq (%r12, %rbx, 8), %rdi # next string in rdi
	
	call strlen 
	cmpq %r14, %rax # compare return with r14
	jge shortNext

	movq %rax, %r14
	movq (%r12, %rbx, 8), %r13

shortNext:

	incq %rbx # inc. counter
	jmp shortLoop

shortDone:
	
	movq $pri, %rdi # printing format in 1st para.
	movq %r13, %rsi # leats str. in 2nd para.
	
	xorq %rax, %rax # for calling printf
	call printf	

	#Callee Saved Registers
	popq %r14
	popq %r13
	popq %r12
	popq %rbp
	popq %rbx
	
	leave
	ret
.size shortString, .-shortString

# Sorts str. ptrs. from shortest to longest str. length
# rdi = ptr. to str.
# rsi = num. of str.
.globl sortStrings
	.type sortStrings, @function

sortStrings:
	
	pushq %rbp # stack base
	movq %rsp, %rbp # stack ptr.

	# Callee-Saved Registers
	pushq %rbx # i
	pushq %r12 # base ptr.
	pushq %r13 # num. of str.
	pushq %r14 # min. found
	pushq %r15 # j

	movq %rdi, %r12 # base ptr.
	movq %rsi, %r13 # num. of str.

	movq $0, %rbx # counter i = 0

stringOut:
	
	cmpq %r13, %rbx # check r13 to rbx (chk. count)
	jge stringDone 

	movq %rbx, %r14 # save min.
	movq %rbx, %r15 # j = i
	incq %r15 # j = i + 1

stringIn:

	cmpq %r13, %r15 # chk. j >= num. of str.
	jge swap

	movq (%r12, %r15, 8), %rdi # get string[j]
	call strlen
	movq %rax, %r8 # put length of j in r8
	
	movq (%r12, %r14, 8), %rdi # get string min.

	pushq %r8 # save length of j val.
	call strlen 
	popq %r8 # get back value
	
	cmpq %rax, %r8 # chk. min >= j
	jge stringNextIn 
	
	movq %r15, %r14 # new min.

stringNextIn:
	
	incq %r15 # next j
	jmp stringIn

stringNextOut:

	incq %rbx # next i
	jmp stringOut
swap:

	cmpq %rbx, %r14 # chk if min. is i
	je stringNextOut # go to next i

	movq (%r12, %rbx, 8), %r9 # temp = string[i]
	movq (%r12, %r14, 8), %r10 # temp2 = string min.
	movq %r10, (%r12, %rbx, 8) # string[i] = temp2
	movq %r9, (%r12,%r14, 8) # string min. = temp

	jmp stringNextOut 

stringDone:
	
	# Callee-Saved Registers

	popq %r15
	popq %r14
	popq %r13
	popq %r12
	popq %rbx

	leave
	ret
.size sortStrings, .-sortStrings

# prints all strings based on 3rd para. 
# 0 = str. version, 1 = word version
# rdi = ptr. to str.
# rsi = num. of str.
# rdx = 0 or 1
.globl printAll
	.type printAll, @function

printAll:
		
	pushq %rbp # stack base
	movq %rsp, %rbp # stack ptr.
	
	# Callee-Saved Registers
	pushq %rbx # counter
	pushq %r12 # base
	pushq %r13 # num. of str.
	pushq %r14 # val. of 0 or 1 ( str. = 0, word = 1)
	
	movq %rdi, %r12 # get base ptr.
	movq %rsi, %r13 # get num. of str.
	movq %rdx, %r14 # get value
	movq $0, %rbx # counter i = 0
	
	cmpq $0, %r14 # chk. if r14 = 0 do str.
	je priStrLoop

	jmp priWordLoop # otherwise do word

priStrLoop:
	
	cmpq %r13, %rbx # chk counter < num. of str.
	jge priDone

	movq $sortPri, %rdi # printing format in rdi
	movq (%r12, %rbx, 8), %rsi # str. to be printed
	
	xorq %rax, %rax # needed to call printf
	call printf 

	incq %rbx # inc counter
	jmp priStrLoop

priWordLoop:

	cmpq %r13, %rbx # chk. counter < num. of str.
	jge priDone
	
	movq (%r12, %rbx, 8), %rdi # get str. to be counted
	call countWords
	
	movq $wordPri, %rdi # printing format in 1st para.
	movq %rax, %rsi # save counted in 2nd para.
	movq (%r12, %rbx, 8), %rdx # save str. in 3rd para.
	
	xorq %rax, %rax # needed for printf
	call printf
	
	incq %rbx # inc counter
	jmp priWordLoop
	
priDone:
	
	# Callee-Saved Registers
	popq %r14
	popq %r13
	popq %r12
	popq %rbx
	
	leave
	ret

.size printAll, .-printAll

# Count words from given from str. ptr. 
# rdi = ptr. to str.
# rax = returned num. of words 
.globl countWords
	.type countWords, @function

countWords:
	
	# Caller Saved Registers
	movq $0, %r8 # word count
	movq $0, %rcx # chk if in word (0 - no, 1 - yes)
	movq $0, %rdx # char. in word (word[i])

countLoop:

	movb (%rdi, %rdx), %al # get char [rdx] in al
	cmpb $0, %al # chk if EOS (\0)
	je countDone

	cmpb $' ', %al # check is space
	je foundSpace

	cmpq $0, %rcx # chk if still in a word
	jne nextChar
	
	incq %r8 # inc. word count
	movq $1, %rcx # mark as in word
	jmp nextChar # go to nextChar
	
foundSpace:

	movq $0, %rcx # mark as NOT in word

nextChar:

	incq %rdx # move char index
	jmp countLoop 

countDone:

	movq %r8, %rax # move answer to rax

	ret # back to function

.size countWords, .-countWords

# Finds str. with shortest words given str. ptrs. and num. of str.
# rdi = ptr. to str.
# rsi = num. of str.
.globl shortWord
	.type shortWord, @function

shortWord:

	pushq %rbp # stack base
	movq %rsp, %rbp # stack ptr.
	
	# Callee-Saved Registers
	pushq %rbx # counter
	pushq %r12 # num. of str.
	pushq %r13 # base str.
	pushq %r14 # least string
	pushq %r15 # least words

	movq %rdi, %r13 # base ptr. in 13
		movq (%r13), %r14 # 1st str is 'shortest'
		movq %r14, %rdi
	call countWords
		movq %rax, %r15 # save wrod count of 1st
	
	movq %rsi, %r12 # num. of str. in 12
	movq $1, %rbx # counter i = 0

wordLoop:
	cmpq %r12, %rbx # chk counter 
	jge wordDone

	movq (%r13, %rbx, 8), %rdi # get curr. str. in rdi
	call countWords
	
	cmpq %r15, %rax # compare curr. count with min. 
	jge wordNext

	movq %rax, %r15 # new min.
	movq (%r13, %rbx, 8), %r14 # save str.

wordNext:

	incq %rbx # next dtr.
	jmp wordLoop

wordDone:
	
	movq $wordPri, %rdi # printing format in rdi
	movq %r15, %rsi # least word count
	movq %r14, %rdx # least str.
	
	xorq %rax, %rax # needed for printf
	call printf
	
	# Callee Saved
	popq %r15
	popq %r14
	popq %r13
	popq %r12
	popq %rbx

	leave
	ret

.size shortWord, .-shortWord

# Sorts str. ptrs. from fewest words to most words
# rdi = ptr. to str.
# rsi = num. to str.
.globl sortWords
	.type sortWords, @function

sortWords:

	pushq %rbp # stack base
	movq %rsp, %rbp # stack ptr.

	# Callee-Saved Registers
	pushq %rbx # counter i
	pushq %r12 # base ptr.
	pushq %r13 # num. of str.
	pushq %r14 # min. found
	pushq %r15 # counter j

	movq %rdi, %r12 # base ptr.
	movq %rsi, %r13 # num. of str.

	movq $0, %rbx # counter i = 0

wordOut:
	
	cmpq %r13, %rbx # chk if i < num. of str.
	jge wordSortDone

	movq %rbx, %r14 # curr. str. has min. words
	
	movq %rbx, %r15 # j = i
	incq %r15 # j = i + 1

wordIn:
	
	cmpq %r13, %r15 # chk. j >= count
	jge swapWord

	movq (%r12, %r15, 8), %rdi # get string[j]
	call countWords
	movq %rax, %r8

	movq (%r12, %r14, 8), %rdi # get string min.
	pushq %r8
	call countWords
	popq %r8

	cmpq %rax, %r8 # chk. min >= j
	jge wordNextIn

	movq %r15, %r14 # new min.

wordNextIn:
	
	incq %r15 # inc. j
	jmp wordIn

wordNextOut:
	
	incq %rbx # inc. i
	jmp wordOut

swapWord:
	
	cmpq %rbx, %r14 # chk. if min = i
	je wordNextOut # if equal no swap

	movq (%r12, %rbx, 8), %r9 # temp = string[i]
	movq (%r12, %r14, 8), %r10 # temp2 = string min.

	movq %r10, (%r12, %rbx, 8) # string[i] = temp2
	movq %r9, (%r12, %r14, 8) # string min. = temp

	jmp wordNextOut

wordSortDone:
	
	#Callee-Saved Reigsters
	popq %r15
	popq %r14
	popq %r13
	popq %r12
	popq %rbx

	leave
	ret

.size sortWords, .-sortWords

# Calc. padding needed for alignment to curr. size
# rdi = curr. total 
# rsi = curr. alignment
# rax = return padding
.globl getPadding
	.type getPadding, @function

getPadding:
	
	movq %rdi, %rax # move curr. to rax to divide
	movq $0, %rdx # set to 0 for remainder
	divq %rsi # size % alignment in rdx

	cmpq $0, %rdx # chk. if aligned
	je noPadding

	movq %rsi, %rax # move alignment
	subq %rdx, %rax # alignment - remainder = padding
	ret
	
noPadding:
	
	movq $0, %rax # no padding needed
	ret

.size getPadding, .-getPadding

# Gets size, alignemnt, and padding from cmd. line argc/argv
# rdi = argc
# rsi = argv
.globl infomation
	.type infomation, @function

infomation:

	pushq %rbp # stack base
	movq %rsp, %rbp # stack pointer

	# Callee-Saved Register
	pushq %rbx # counter
	pushq %r12 # alignment
	pushq %r13 # alignment
	pushq %r14 # argc
	pushq %r15 # argv

	movq %rdi, %r14 # argc in r14
	movq %rsi, %r15 # argv in r15

	movq $0, %r12 # curr. alignemnt size 
	movq $1, %r13 # max. alignment known
	
	movq $1, %rbx # starting at argv[1]

infoLoop:
	
	cmpq %r14, %rbx # check if counter < argc
	jge infoDone

	movq (%r15, %rbx, 8), %r10 # get string in argv[i]
	movb (%r10), %al # get 1st char. from argv[i]

	# check what 1st char. type is

	cmpb $'c', %al
	je infoOne

	cmpb $'s', %al
	je infoTwo

	cmpb $'i', %al
	je infoFour
	
	cmpb $'f', %al
	je infoFour
	
	cmpb $'l', %al
	je infoEight

	cmpb $'d', %al
	je infoEight

	jmp infoNext

# r8 holds size, r9 holds alignment

infoOne:
	
	movq $1, %r8 
	movq $1, %r9
	jmp infoType

infoTwo:
	
	movq $2, %r8
	movq $2, %r9
	jmp infoType

infoFour:

	movq $4, %r8
	movq $4, %r9
	jmp infoType

infoEight:
	
	movq $8, %r8
	movq $8, %r9
	jmp infoType

infoType:
	
	cmpq %r13, %r9 # check curr. alignment to max alignment
	jle infoA 

	movq %r9, %r13 # update alignment

infoA:

	movq %r12, %rdi # curr. total size in 1st para. 
	movq %r9, %rsi # known curr. alignemnt of argv[i] in 2nd para.

	call getPadding
	movq %rax, %r11 # save padding in r11
	
	addq %r11, %r12 # add to total size

	pushq %r8 # saving to stack for printf

	movq $singlePri, %rdi 
	movq %r10, %rsi # name
	movq %r8, %rdx # size
	movq %r9, %rcx # alignment
	movq %r11, %r8 # padding

	xorq %rax, %rax
	call printf

	popq %r8 # bring back value

	addq %r8, %r12 # add to total size 

infoNext:

	incq %rbx # next argv
	jmp infoLoop 

infoDone:
	
	movq %r12, %rdi # total size in rdi
	movq %r13, %rsi # max alignment in rsi
	
	call getPadding 

	addq %rax, %r12 # save padding in r12

	# Printing format

	movq $totalPri, %rdi
	movq %r12, %rsi 
	movq %r13, %rdx

	xorq %rax, %rax
	call printf

	# Callee-Saved Registers

	popq %r15
	popq %r14
	popq %r13
	popq %r12
	popq %rbx

	leave
	ret
.size infomation, .-infomation
