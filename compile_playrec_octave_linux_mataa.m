function compile_playrec_octave_linux_mataa(varargin)

% compile_playrec_octave_linux_mataa
% compile_playrec_octave_linux_mataa('noninteractive')
% compile_playrec_octave_linux_mataa(..., name, value, ...)
%
% Compile PlayRec for GNU Octave on Linux with ALSA (for use with MATAA).
%
% Without arguments, the build options are asked for interactively.
%
% With 'noninteractive', no questions are asked and the defaults are used
% (debug = 0, verbose = 0, case_insensitive = 0, PortAudio found in lib/).
% Errors are raised as Octave errors, so that a calling script (e.g.
% octave --eval "compile_playrec_octave_linux_mataa('noninteractive')")
% exits with a non-zero status if the build fails.
%
% Options (name, value), in both modes (in interactive mode they set the
% suggested defaults):
%   'portaudio_path'    PortAudio source directory (default: found in lib/)
%   'debug'             0 or 1
%   'verbose'           0 or 1
%   'case_insensitive'  0 or 1
%
% The compiled playrec.mex is placed in the PlayRec folder (the folder of
% this file), independent of the current working directory.

% Make sure we can see external m files, even if this file is not in the
% current working directory but on the path somewhere
mfilepath = mfilename('fullpath');
mfilepath = mfilepath(1:end-length(mfilename));

addpath([mfilepath,'m_files'])

if ~is_os('UNIX')
	error('This function is meant to run on Linux/UNIX only.')
end

if ~is_octave
	error('This function is meant to run on GNU Octave only.')
end

% parse arguments:
interactive = 1;
opts = struct();
args = varargin;
if ~isempty(args) && ischar(args{1}) && strcmpi(args{1}, 'noninteractive')
	interactive = 0;
	args(1) = [];
end
if mod(length(args), 2) ~= 0
	error('compile_playrec_octave_linux_mataa: options must be given as name/value pairs.')
end
known = {'portaudio_path', 'debug', 'verbose', 'case_insensitive'};
for k = 1:2:length(args)
	name = args{k};
	if ~ischar(name) || ~any(strcmpi(name, known))
		error('compile_playrec_octave_linux_mataa: unknown option ''%s'' (known: %s).', num2str(name), strjoin(known, ', '))
	end
	opts.(lower(name)) = args{k+1};
end

if ~isfield(opts, 'portaudio_path')
	opts.portaudio_path = find_folder(mfilepath, '.*portaudio.*', {'src/common', ...
	                                                               'src/hostapi', ...
	                                                               'src/os', ...
	                                                               'include' ...
	                                                              }, 5);
end

if ~interactive && isempty(opts.portaudio_path)
	error(['compile_playrec_octave_linux_mataa: PortAudio source not found in %slib/. ', ...
	       'Download pa_stable_v190700_20210406.tgz from https://files.portaudio.com/archives/ ', ...
	       'and extract it to lib/ (see COMPILE_AND_INSTALL_ON_LINUX.txt).'], mfilepath)
end

% build in the PlayRec folder, so playrec.mex ends up there:
old_dir = pwd;
unwind_protect
	cd(mfilepath);
	failed = compile_playrec_octave_linux_mataa_cmd(opts, interactive);
unwind_protect_cleanup
	cd(old_dir);
end_unwind_protect

if failed
	error('compile_playrec_octave_linux_mataa: compiling PlayRec failed, see the messages above.')
end
